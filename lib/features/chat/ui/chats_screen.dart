import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ergasiagr/app/theme.dart';
import 'package:ergasiagr/core/widgets/empty_state.dart';
import 'package:ergasiagr/core/widgets/skeleton_loader.dart';
import 'package:ergasiagr/services/local/local_auth_service.dart';
import 'package:ergasiagr/services/local/local_store.dart';
import 'package:intl/intl.dart';

import 'package:ergasiagr/features/chat/data/chat_repo.dart';
import 'package:ergasiagr/features/chat/ui/chat_room_screen.dart';
import 'package:ergasiagr/features/chat/ui/new_chat_screen.dart';
import 'package:ergasiagr/features/profile/ui/settings_screen.dart';

// ✅ l10n
import 'package:ergasiagr/l10n/app_localizations.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

Map<String, dynamic> asMap(dynamic v) {
  if (v is Map) return Map<String, dynamic>.from(v);
  return <String, dynamic>{};
}

Widget _buildAvatar(String name, {double size = 44, Color? forceColor}) {
  final colors = [AppColors.primary, AppColors.employerPrimary, AppColors.green, AppColors.blue, const Color(0xFFDB2777), const Color(0xFF0891B2)];
  final color = forceColor ?? colors[name.isEmpty ? 0 : name.codeUnitAt(0) % colors.length];
  final letter = name.isEmpty ? '?' : name[0].toUpperCase();
  return Container(
    width: size, height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    child: Center(child: Text(letter, style: GoogleFonts.sora(color: Colors.white, fontWeight: FontWeight.bold, fontSize: size * 0.38))),
  );
}

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  final ChatRepo _repo = ChatRepo();
  int _refreshKey = 0;
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    FirebaseMessaging.instance.requestPermission();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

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
      try {
        await _repo.deleteChatForMe(chatId);
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Σφάλμα κατά τη διαγραφή')),
          );
        }
      }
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
        try {
          await _repo.deleteChatForAll(chatId);
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Σφάλμα κατά τη διαγραφή')),
            );
          }
        }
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
    final myUid = LocalAuthService.instance.currentUser?.uid ?? '';

    final bottomInset = MediaQuery.of(context).padding.bottom;
    final navHeight = kBottomNavigationBarHeight; // 56
    final bottomReserved = navHeight + bottomInset;
    final fabLift = bottomReserved + 12;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          StreamBuilder<LocalQuerySnapshot>(
        key: ValueKey(_refreshKey),
        stream: _repo.myInbox(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('${l10n.error}: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            final topReserved = MediaQuery.of(context).padding.top + 108;
            return ListView.separated(
              padding: EdgeInsets.fromLTRB(12, topReserved + 8, 12, 24),
              itemCount: 4,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, __) => const ChatItemSkeleton(),
            );
          }

          final docs = snapshot.data?.docs ?? [];

          // Filter: not hidden, has real messages (lastMessageAt must exist)
          final chats = docs
              .where((d) => (d.data()?['hidden'] != true))
              .where((d) => (d.data()?['lastMessageAt'] != null))
              .toList();

          final topReserved = MediaQuery.of(context).padding.top + 108;

          final filteredChats = _searchQuery.isEmpty
              ? chats
              : chats.where((d) {
                  final nickname = (d.data()?['otherNickname'] ?? '').toString().toLowerCase();
                  return nickname.contains(_searchQuery);
                }).toList();

          if (filteredChats.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.only(top: topReserved + 8, bottom: fabLift + 24),
                children: [
                  SizedBox(
                    height: 300,
                    child: EmptyState(
                      emoji: _searchQuery.isNotEmpty ? '🔍' : '💬',
                      title: _searchQuery.isNotEmpty
                          ? 'Δεν βρέθηκε συνομιλία'
                          : 'Δεν έχεις συνομιλίες',
                      subtitle: _searchQuery.isNotEmpty
                          ? 'Δοκίμασε διαφορετική αναζήτηση'
                          : 'Βρες έναν χρήστη και στείλε το πρώτο μήνυμα',
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(12, topReserved + 8, 12, fabLift + 24),
              itemCount: filteredChats.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final doc = filteredChats[i];
                final data = doc.data() ?? {};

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
                if (ts is String) {
                  final dt = DateTime.tryParse(ts);
                  if (dt != null) {
                    timeText = DateFormat('HH:mm').format(dt.toLocal());
                  }
                } else if (ts is int) {
                  timeText = DateFormat('HH:mm').format(
                      DateTime.fromMillisecondsSinceEpoch(ts).toLocal());
                }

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

                  final avatarWidget = avatarProvider != null
                      ? CircleAvatar(radius: 22, backgroundImage: avatarProvider)
                      : _buildAvatar(title, size: 44);

                  return Dismissible(
                    key: ValueKey(realChatId),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      decoration: BoxDecoration(
                        color: Colors.red.shade400,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.delete_outline, color: Colors.white, size: 24),
                          SizedBox(height: 2),
                          Text(
                            'Απόκρυψη',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    confirmDismiss: (_) async {
                      try {
                        await _repo.deleteChatForMe(realChatId);
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Σφάλμα κατά τη διαγραφή')),
                          );
                        }
                        return false; // don't dismiss if it failed
                      }
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Η συνομιλία αποκρύφθηκε'),
                            action: SnackBarAction(
                              label: 'Αναίρεση',
                              onPressed: () async {
                                await _repo.unhideChat(realChatId);
                              },
                            ),
                            duration: const Duration(seconds: 4),
                          ),
                        );
                      }
                      return true;
                    },
                    child: GestureDetector(
                    onTap: () async {
                      if (!context.mounted) return;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatRoomScreen(chatId: realChatId, otherName: title),
                        ),
                      );
                      try {
                        await _repo.markSeen(realChatId);
                      } catch (_) {}
                    },
                    onLongPress: () async {
                      await _confirmDeleteChat(context, realChatId);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border, width: 1.5),
                      ),
                      child: Row(
                        children: [
                          avatarWidget,
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.sora(
                                          fontSize: 14,
                                          fontWeight: unreadInt > 0 ? FontWeight.w700 : FontWeight.w600,
                                          color: AppColors.text,
                                        ),
                                      ),
                                    ),
                                    if (timeText.isNotEmpty)
                                      Text(
                                        timeText,
                                        style: GoogleFonts.dmSans(
                                          fontSize: 11,
                                          color: AppColors.sub,
                                        ),
                                      ),
                                  ],
                                ),
                                if (lastMessage.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    lastMessage,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.dmSans(
                                      fontSize: 12,
                                      color: unreadInt > 0 ? AppColors.text : AppColors.sub,
                                      fontWeight: unreadInt > 0 ? FontWeight.w600 : FontWeight.normal,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (unreadInt > 0) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                unreadInt.toString(),
                                style: GoogleFonts.sora(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    ), // GestureDetector
                  ); // Dismissible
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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Text(
                          l10n.chat,
                          style: GoogleFonts.sora(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: AppColors.text,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.settings_outlined, color: AppColors.text),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const SettingsScreen()),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _searchQuery = v.trim().toLowerCase()),
                      style: GoogleFonts.dmSans(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Αναζήτηση συνομιλίας...',
                        hintStyle: GoogleFonts.dmSans(fontSize: 14, color: AppColors.sub),
                        prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.sub),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppColors.border, width: 1.5),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppColors.border, width: 1.5),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppColors.primary, width: 1.5),
                        ),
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
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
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

