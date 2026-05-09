import 'package:cached_network_image/cached_network_image.dart';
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

                // Read other-user meta from the inbox doc itself (denormalized
                // by Cloud Functions onInboxCreated / onUserMetaChanged in
                // functions/index.js). The previous implementation opened
                // one users/{otherUid}.snapshots() listener PER chat row —
                // a 50-chat user would hold 50 live listeners on top of
                // every other thing the app does. This trade-off drops the
                // realtime presence dot from the list (presence is still
                // shown inside the chat room itself).
                {
                  final isDeleted = data['otherDeleted'] == true;
                  final isEl =
                      Localizations.localeOf(context).languageCode == 'el';

                  final nickname =
                      (data['otherNickname'] ?? '').toString().trim();
                  final title = isDeleted
                      ? (isEl ? 'Διαγραμμένος χρήστης' : 'Deleted user')
                      : (nickname.isNotEmpty ? nickname : l10n.userGeneric);

                  final avatar = (data['otherAvatar'] ?? '').toString().trim();
                  ImageProvider? avatarProvider;
                  if (!isDeleted) {
                    if (avatar.startsWith('assets/')) {
                      avatarProvider = AssetImage(avatar);
                    } else if (avatar.startsWith('http')) {
                      avatarProvider = CachedNetworkImageProvider(avatar);
                    }
                  }

                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          isDeleted ? Colors.grey.shade300 : null,
                      backgroundImage: avatarProvider,
                      child: avatarProvider == null
                          ? Icon(
                              isDeleted ? Icons.person_off : Icons.person,
                              color: isDeleted ? Colors.grey.shade600 : null,
                            )
                          : null,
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
                }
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
