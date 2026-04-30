import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:mixalis_app/features/chat/data/chat_repo.dart';
import 'package:mixalis_app/features/chat/ui/chat_room_screen.dart';
import 'package:mixalis_app/features/chat/ui/new_chat_screen.dart';
import 'package:mixalis_app/features/profile/ui/settings_screen.dart';

// ✅ l10n
import 'package:mixalis_app/l10n/app_localizations.dart';

Map<String, dynamic> asMap(dynamic v) {
  if (v is Map) return Map<String, dynamic>.from(v);
  return <String, dynamic>{};
}

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  final ChatRepo _repo = ChatRepo();
  int _refreshKey = 0;

  Future<void> _confirmDeleteChat(
      BuildContext context,
      String chatId,
      ) async {
    final l10n = AppLocalizations.of(context)!;

    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.chatDeleteTitle),
        content: Text(l10n.chatDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'me'),
            child: Text(l10n.chatDeleteOnlyMe),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'all'),
            child: Text(l10n.chatDeleteForAll),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, null),
            child: Text(l10n.cancel),
          ),
        ],
      ),
    );

    if (choice == 'me') {
      await _repo.deleteChatForMe(chatId);
      return;
    }

    if (choice == 'all') {
      final sure = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.confirmTitle),
          content: Text(l10n.chatDeleteForAllConfirmBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.delete),
            ),
          ],
        ),
      );

      if (sure == true) {
        await _repo.deleteChatForAll(chatId);
      }
    }
  }

  Future<void> _refresh() async {
    setState(() => _refreshKey++);
    // Small delay so the indicator is visible
    await Future.delayed(const Duration(milliseconds: 400));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final myUid = FirebaseAuth.instance.currentUser!.uid;

    final bottomInset = MediaQuery.of(context).padding.bottom;
    final navHeight = kBottomNavigationBarHeight; // 56
    final bottomReserved = navHeight + bottomInset;
    final fabLift = bottomReserved + 12;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        key: ValueKey(_refreshKey),
        stream: _repo.myInbox(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('${l10n.error}: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];

          // Filter: not hidden, has real messages (lastMessageAt must exist)
          final chats = docs
              .where((d) => (d.data()['hidden'] != true))
              .where((d) => (d.data()['lastMessageAt'] != null))
              .toList();

          final topReserved = MediaQuery.of(context).padding.top + 56;

          if (chats.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.only(top: topReserved + 8, bottom: fabLift + 24),
                children: [
                  SizedBox(
                    height: 200,
                    child: Center(child: Text(l10n.noChatsYet)),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.only(
                top: topReserved + 8,
                bottom: fabLift + 24,
              ),
              itemCount: chats.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final doc = chats[i];
                final data = doc.data();

                // IMPORTANT: realChatId fallback
                final realChatId = (data['chatId'] ?? doc.id).toString();

                final otherUid = (data['otherUid'] ?? '').toString();
                if (otherUid.isEmpty || otherUid == myUid) {
                  return const SizedBox.shrink();
                }

                final lastMessageRaw = (data['lastMessage'] ?? '').toString().trim();
                final lastMessage = lastMessageRaw;

                final unread = data['unreadCount'];
                final unreadInt = unread is int ? unread : int.tryParse('$unread') ?? 0;

                String timeText = '';
                final ts = data['lastMessageAt'];
                if (ts is Timestamp) {
                  timeText = DateFormat('HH:mm').format(ts.toDate().toLocal());
                }

                // ✅ user card (might fail if permissions / doc missing)
                return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                  stream: FirebaseFirestore.instance.collection('users').doc(otherUid).snapshots(),
                  builder: (context, userSnap) {
                    Map<String, dynamic> otherData = {};
                    if (userSnap.hasData && userSnap.data != null) {
                      otherData = userSnap.data!.data() ?? {};
                    }

                    final nickname = (otherData['nickname'] ?? '').toString().trim();
                    final email = (otherData['email'] ?? '').toString().trim();
                    final title = nickname.isNotEmpty
                        ? nickname
                        : (email.isNotEmpty ? email : l10n.userGeneric);

                    final dotColor = presenceColor(otherData);
                    final avatar = (otherData['avatar'] ?? '').toString().trim();

                    ImageProvider? avatarProvider;
                    if (avatar.startsWith('assets/')) {
                      avatarProvider = AssetImage(avatar);
                    } else if (avatar.startsWith('http')) {
                      avatarProvider = NetworkImage(avatar);
                    }

                    return ListTile(
                      leading: Stack(
                        children: [
                          CircleAvatar(
                            backgroundImage: avatarProvider,
                            child: avatarProvider == null ? const Icon(Icons.person) : null,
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
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (timeText.isNotEmpty)
                            Text(timeText, style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                      subtitle: lastMessage.isNotEmpty ? Text(
                        lastMessage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ) : null,
                      trailing: unreadInt > 0
                          ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          unreadInt.toString(),
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      )
                          : null,

                      // ✅ FIX: ΠΡΩΤΑ μπαίνουμε στο chat. Μετά κάνουμε markSeen "σιωπηλά".
                      onTap: () async {
                        if (!context.mounted) return;

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatRoomScreen(chatId: realChatId),
                          ),
                        );

                        // fire-and-forget (δεν αφήνουμε permission-denied να χαλάσει UI)
                        try {
                          await _repo.markSeen(realChatId);
                        } catch (_) {}
                      },

                      onLongPress: () async {
                        await _confirmDeleteChat(context, realChatId);
                      },
                    );
                  },
                );
              },
            ),
          );
          },
          ),
          // -------- Floating header --------
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
                child: Row(
                  children: [
                    Text(
                      l10n.chat,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.settings_outlined, color: Colors.white),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SettingsScreen()),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 110),
        child: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NewChatScreen()),
            );
          },
          child: const Icon(Icons.edit),
        ),
      ),
    );
  }
}

Color presenceColor(Map<String, dynamic>? userData) {
  final presence = asMap(userData?['presence']);
  final state = (presence['state'] ?? 'offline').toString();

  final ts = presence['lastActiveAt'];
  DateTime? last;
  if (ts is Timestamp) last = ts.toDate();

  if (last == null) return Colors.red;

  final diff = DateTime.now().difference(last);
  if (diff.inMinutes >= 2) return Colors.red;

  if (state == 'online') return Colors.green;
  if (state == 'idle') return Colors.amber;
  return Colors.red;
}
