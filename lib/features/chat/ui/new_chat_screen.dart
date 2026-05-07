import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mixalis_app/features/chat/data/chat_repo.dart';
import 'package:mixalis_app/features/chat/ui/chat_room_screen.dart';

import '../../../l10n/app_localizations.dart';

class NewChatScreen extends StatefulWidget {
  const NewChatScreen({super.key});

  @override
  State<NewChatScreen> createState() => _NewChatScreenState();
}

class _NewChatScreenState extends State<NewChatScreen> {
  final _repo = ChatRepo();
  final _myUid = FirebaseAuth.instance.currentUser!.uid;

  final _search = TextEditingController();
  String _q = '';

  // Pagination — without this we'd stream up to 200 user docs on every open
  // (full read at any user count above the limit). At 100k MAU this dominates
  // both cost and cold-start time.
  static const int _pageSize = 50;
  int _pageLimit = _pageSize;
  bool _hasMoreLikely = true;
  late final ScrollController _scroll;

  @override
  void initState() {
    super.initState();
    _scroll = ScrollController()..addListener(_onScroll);
  }

  @override
  void dispose() {
    _search.dispose();
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients || !_hasMoreLikely) return;
    final pos = _scroll.position;
    if (pos.pixels >= pos.maxScrollExtent - 600) {
      if (mounted) setState(() => _pageLimit += _pageSize);
    }
  }

  String _cleanAvatar(dynamic v) {
    if (v is! String) return '';
    final s = v.trim();

    if (s.replaceAll('"', '').isEmpty) return '';
    if (!s.startsWith('assets/')) return '';

    return s;
  }

  String _presenceState(Map<String, dynamic> user) {
    final p = user['presence'];
    if (p is Map) {
      final state = p['state'];
      if (state is String && state.isNotEmpty) return state;
    }
    if (p is String && p.isNotEmpty) return p;
    return 'offline';
  }

  int _presenceRank(Map<String, dynamic> user) {
    final state = _presenceState(user);
    if (state == 'online') return 0;
    if (state == 'idle') return 1;
    return 2;
  }

  bool _matches(Map<String, dynamic> user, String q) {
    if (q.isEmpty) return true;

    final nickname = (user['nickname'] ?? '').toString().toLowerCase();
    final email = (user['email'] ?? '').toString().toLowerCase();
    return nickname.contains(q) || email.contains(q);
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad =
        kBottomNavigationBarHeight + MediaQuery.of(context).padding.bottom + 12;
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.newMessage),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
            child: TextField(
              controller: _search,
              onChanged: (v) => setState(() => _q = v.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: l10n.searchNicknameOrEmail,
                prefixIcon: const Icon(Icons.search),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
            ),
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .orderBy(FieldPath.documentId)
            .limit(_pageLimit)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          // Stop expanding the page once Firestore returns less than asked for.
          if (snapshot.data!.docs.length < _pageLimit) {
            _hasMoreLikely = false;
          } else {
            _hasMoreLikely = true;
          }

          final all = snapshot.data!.docs
              .where((d) => d.id != _myUid)
              .map((d) => {'uid': d.id, ...d.data()})
              .toList();

          final filtered = all.where((u) => _matches(u, _q)).toList();

          filtered.sort((a, b) {
            final ra = _presenceRank(a);
            final rb = _presenceRank(b);
            if (ra != rb) return ra.compareTo(rb);

            final an = (a['nickname'] ?? a['email'] ?? '')
                .toString()
                .toLowerCase();
            final bn = (b['nickname'] ?? b['email'] ?? '')
                .toString()
                .toLowerCase();
            return an.compareTo(bn);
          });

          if (filtered.isEmpty) {
            return Center(child: Text(l10n.userNotFound));
          }

          return ListView.separated(
            controller: _scroll,
            padding: EdgeInsets.only(bottom: bottomPad),
            itemCount: filtered.length + (_hasMoreLikely ? 1 : 0),
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              if (i >= filtered.length) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                );
              }
              final u = filtered[i];
              final uid = u['uid'] as String;

              final nickname = (u['nickname'] ?? '').toString();
              final email = (u['email'] ?? '').toString();
              final avatar = _cleanAvatar(u['avatar']);

              final title = nickname.isNotEmpty ? nickname : email;
              final dotColor = presenceColor(u);

              return ListTile(
                leading: Stack(
                  children: [
                    CircleAvatar(
                      backgroundImage: avatar.isNotEmpty
                          ? AssetImage(avatar)
                          : null,
                      child: avatar.isEmpty ? const Icon(Icons.person) : null,
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: dotColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
                title: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: nickname.isNotEmpty
                    ? Text(email, maxLines: 1, overflow: TextOverflow.ellipsis)
                    : null,
                onTap: () async {
                  final chatId = await _repo.getOrCreateChat(uid);
                  if (!context.mounted) return;
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatRoomScreen(chatId: chatId),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

Color presenceColor(Map<String, dynamic>? userData) {
  final p = userData?['presence'];

  String state = 'offline';
  dynamic ts;

  if (p is Map) {
    state = (p['state'] ?? 'offline').toString();
    ts = p['lastActiveAt'];
  } else if (p is String) {
    state = p;
    ts = userData?['lastActiveAt'];
  } else {
    state = (userData?['presenceState'] ?? 'offline').toString();
    ts = userData?['lastActiveAt'];
  }

  DateTime? last;
  if (ts is Timestamp) last = ts.toDate();

  if (last == null) return Colors.red;

  final diff = DateTime.now().difference(last);
  if (diff.inMinutes >= 2) return Colors.red;

  if (state == 'online') return Colors.green;
  if (state == 'idle') return Colors.amber; // πιο καθαρό από yellow
  return Colors.red;
}
