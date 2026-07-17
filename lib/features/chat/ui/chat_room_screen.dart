import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ergasiagr/app/theme.dart';
import 'package:ergasiagr/services/local/local_auth_service.dart';
import 'package:ergasiagr/services/local/local_store.dart';
import 'package:intl/intl.dart';

import 'package:ergasiagr/features/chat/data/chat_repo.dart';
import 'package:ergasiagr/core/utils/presence_color.dart';
import 'package:ergasiagr/features/report/report_repo.dart';
import 'package:ergasiagr/l10n/app_localizations.dart';

// ✅ NEW: local notifications (για να σβήνει το dropdown notification)
import 'package:ergasiagr/services/notification_services.dart';

Map<String, dynamic> asMap(dynamic v) {
  if (v is Map) return Map<String, dynamic>.from(v);
  return <String, dynamic>{};
}

String s(dynamic v) => (v ?? '').toString();

class ChatRoomScreen extends StatefulWidget {
  final String chatId;
  final String? otherName; // pre-loaded name from inbox
  const ChatRoomScreen({super.key, required this.chatId, this.otherName});

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen>
    with WidgetsBindingObserver {
  final FocusNode _focusNode = FocusNode();
  final _repo = ChatRepo();
  final _reportRepo = ReportRepo();

  final _controller = TextEditingController();
  final _uid = LocalAuthService.instance.currentUser?.uid ?? '';

  Timer? _typingTimer;
  bool _otherIsTyping = false;
  String? _otherUid;

  // ✅ Scroll to bottom/newest
  final ScrollController _scroll = ScrollController();

  bool _didInitialMarkSeen = false;
  int _refreshKey = 0;

  bool _seenByOther = false;
  StreamSubscription<LocalDocSnapshot>? _chatDocSub;
  StreamSubscription<LocalDocSnapshot>? _otherUserSub;
  Map<String, dynamic>? _otherUserData;

  bool _chatDocReady = false;

  bool _showQuickReplies = false;

  static const _quickReplies = [
    '👋 Γεια σας! Είδα την αγγελία σας.',
    '📋 Μπορείτε να μου στείλετε περισσότερες πληροφορίες;',
    '📅 Πότε μπορείτε να ξεκινήσετε;',
    '✅ Ευχαριστώ για την επικοινωνία!',
    '📞 Μπορούμε να μιλήσουμε τηλεφωνικά;',
    '💼 Έχω εμπειρία στον τομέα.',
    '🤝 Είμαι διαθέσιμος/η άμεσα.',
    '❓ Ποιος είναι ο μισθός για τη θέση;',
    '🗓️ Πότε θα γίνει η συνέντευξη;',
    '👍 Σας ευχαριστώ, ανυπομονώ!',
  ];

  // Pagination — start with the most recent 50 messages, grow when the user
  // scrolls to the oldest end. Without this we'd stream every message of
  // the chat, ever.
  static const int _msgPageSize = 50;
  int _msgLimit = _msgPageSize;
  bool _msgHasMoreLikely = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // ✅ 1) Μηδένισε unreadCount
    // ✅ 2) Mark seen
    _markInboxSeen();
    _repo.markSeen(widget.chatId);

    // ✅ 3) Σβήσε την ειδοποίηση αυτού του chat από το dropdown (local notification)
    NotificationService.cancelChat(widget.chatId);

    _controller.addListener(_onTypingChanged);
    _scroll.addListener(_onMsgScroll);

    _chatDocSub = LocalStore.instance
        .docStream('chats', widget.chatId)
        .listen((snap) {
      if (!snap.exists) {
        if (_chatDocReady) {
          // We've already seen it exist — now it's deleted
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Η συνομιλία διαγράφηκε')),
            );
            Navigator.of(context).popUntil((r) => r.isFirst || r.settings.name == '/chats');
          }
        } else {
          // First emission is exists=false — could be cold cache miss, confirm from server
          LocalStore.instance.get('chats', widget.chatId).then((serverSnap) {
            if (!serverSnap.exists && mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Η συνομιλία δεν βρέθηκε')),
              );
              Navigator.of(context).popUntil((r) => r.isFirst || r.settings.name == '/chats');
            }
            // If server says it exists, just wait for the next stream event with real data
          }).catchError((_) {
            // Network/backend error — stream will recover; stay in chat
          });
        }
        return;
      }
      // Set ready on first exists=true snapshot
      if (!_chatDocReady && mounted) setState(() => _chatDocReady = true);
      final data = snap.data() ?? {};
      final seenMap = (data['seen'] as Map<String, dynamic>?) ?? {};
      final members = (data['members'] as List?)?.cast<String>() ?? [];
      final otherUid = members.firstWhere((x) => x != _uid, orElse: () => '');
      final seenByOther = otherUid.isNotEmpty && seenMap[otherUid] == true;
      final typingMap = asMap(data['typing']);
      final isTyping = otherUid.isNotEmpty && typingMap[otherUid] == true;

      // Subscribe to the other user's doc if we just learned their uid
      if (otherUid.isNotEmpty && otherUid != _otherUid) {
        _otherUserSub?.cancel();
        _otherUserSub = LocalStore.instance
            .docStream('users', otherUid)
            .listen((userSnap) {
          if (mounted) {
            setState(() => _otherUserData = userSnap.data());
          }
        });
      }

      if (mounted) {
        setState(() {
          _seenByOther = seenByOther;
          _otherIsTyping = isTyping;
          _otherUid = otherUid.isNotEmpty ? otherUid : _otherUid;
        });
      }
    });
  }

  void _onMsgScroll() {
    if (!_scroll.hasClients || !_msgHasMoreLikely) return;
    // ListView is reverse:true, so scrolling UP through old messages
    // increases pixels toward maxScrollExtent (the "oldest" end).
    final pos = _scroll.position;
    if (pos.pixels >= pos.maxScrollExtent - 600) {
      if (mounted) setState(() => _msgLimit += _msgPageSize);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Αν γυρίσει από background, ξανα-μηδενίζει (για νέα μηνύματα που ήρθαν ενώ ήσουν μέσα)
    if (state == AppLifecycleState.resumed) {
      _markInboxSeen();
      _repo.markSeen(widget.chatId);

      // ✅ καθάρισε ξανά το notification για το συγκεκριμένο chat
      NotificationService.cancelChat(widget.chatId);
    }
  }

  Future<void> _markInboxSeen() async {
    final uid = LocalAuthService.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      await LocalStore.instance.set('inbox_$uid', widget.chatId, {
        'unreadCount': 0,
        'hidden': false,
        'lastSeenAt': DateTime.now().toIso8601String(),
      }, merge: true);
    } catch (_) {
      // σιωπηλά – δεν θέλουμε να σπάει το UI για αυτό
    }
  }

  void _onTypingChanged() {
    _repo.setTyping(widget.chatId, true);

    _typingTimer?.cancel();
    _typingTimer = Timer(const Duration(milliseconds: 1200), () {
      _repo.setTyping(widget.chatId, false);
    });
  }

  Future<void> _send() async {
    HapticFeedback.lightImpact();
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    _typingTimer?.cancel();
    _repo.setTyping(widget.chatId, false);
    _controller.clear();
    setState(() => _showQuickReplies = false);
    FocusScope.of(context).unfocus();

    try {
      await _repo.sendMessage(widget.chatId, text);

      // ✅ μετά το send, πήγαινε κάτω
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Send failed: $e')),
      );

      // επαναφορά κειμένου
      _controller.text = text;
      _controller.selection =
          TextSelection.collapsed(offset: _controller.text.length);
      FocusScope.of(context).requestFocus(_focusNode);
    }
  }

  void _scrollToBottom() {
    if (!_scroll.hasClients) return;
    // επειδή reverse:true, "κάτω" είναι position 0
    _scroll.animateTo(
      0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    _chatDocSub?.cancel();
    _otherUserSub?.cancel();
    _typingTimer?.cancel();
    _repo.setTyping(widget.chatId, false);
    _controller.removeListener(_onTypingChanged);
    _controller.dispose();
    _focusNode.dispose();
    _scroll.removeListener(_onMsgScroll);
    _scroll.dispose();
    super.dispose();
  }

  // -------------------- snack + error mapping --------------------
  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  String _friendlyReportError(Object e) {
    final l10n = AppLocalizations.of(context)!;
    return l10n.errGeneric;
  }

  // -------------------- message actions --------------------
  Future<void> _showMessageActions({
    required bool isMe,
    required String messageId,
    required String currentText,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.msgActionsTitle),
        content: Text(l10n.msgActionsSubtitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'me'),
            child: Text(l10n.msgDeleteForMe),
          ),
          if (isMe)
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'all'),
              child: Text(l10n.msgDeleteForAll),
            ),
          if (isMe)
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'edit'),
              child: Text(l10n.edit),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, null),
            child: Text(l10n.cancel),
          ),
        ],
      ),
    );

    if (!mounted) return;

    if (choice == 'me') {
      await _repo.deleteMessageForMe(widget.chatId, messageId);
      return;
    }

    if (choice == 'all') {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.msgDeleteForAllTitle),
          content: Text(l10n.msgDeleteForAllBody),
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

      if (ok == true) {
        await _repo.deleteMessageForAll(widget.chatId, messageId);
      }
      return;
    }

    if (choice == 'edit') {
      final ctrl = TextEditingController(text: currentText);
      try {
        final saved = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.edit),
            content: TextField(controller: ctrl, autofocus: true, maxLines: 4),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l10n.save),
              ),
            ],
          ),
        );

        if (!mounted) return;
        final newText = ctrl.text.trim();
        if (saved == true && newText.isNotEmpty && newText != currentText) {
          await _repo.editMessage(widget.chatId, messageId, newText);
        }
      } finally {
        ctrl.dispose();
      }
    }
  }

  // -------------------- report dialog --------------------
  Future<_ReportResult?> _showReportDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final reasons = [
      l10n.reportReasonSpam,
      l10n.reportReasonHarassment,
      l10n.reportReasonHate,
      l10n.reportReasonSexual,
      l10n.reportReasonThreat,
      l10n.reportReasonFake,
      l10n.reportReasonOther,
    ];
    String reason = reasons.first;
    final detailsCtrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.reportTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: reason,
              items: reasons
                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                  .toList(),
              onChanged: (v) => reason = v ?? reason,
              decoration: InputDecoration(labelText: l10n.reportReasonLabel),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: detailsCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: l10n.reportDetailsLabel,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.reportSend),
          ),
        ],
      ),
    );

    if (ok != true) return null;
    return _ReportResult(reason, detailsCtrl.text.trim());
  }

  // -------------------- report user --------------------
  Future<void> _reportUserFromAppBar() async {
    final otherUid = _otherUid;
    if (otherUid == null || otherUid.isEmpty) return;

    final res = await _showReportDialog(context);
    if (res == null) return;

    try {
      await _reportRepo.reportUser(
        reportedUid: otherUid,
        chatId: widget.chatId,
        reason: res.reason,
        details: res.details,
      );

      if (!mounted) return;
      _snack(AppLocalizations.of(context)!.reportSent);
    } catch (e) {
      if (!mounted) return;
      _snack(_friendlyReportError(e));
    }
  }

  // -------------------- block user --------------------
  Future<void> _blockUserFromAppBar() async {
    final otherUid = _otherUid;
    if (otherUid == null || otherUid.isEmpty) return;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Αποκλεισμός χρήστη'),
        content: const Text('Είσαι σίγουρος; Δεν θα μπορείτε να επικοινωνήσετε πια.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Ακύρωση'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Αποκλεισμός', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (ok != true || !mounted) return;

    try {
      await _reportRepo.blockUser(otherUid);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ο χρήστης αποκλείστηκε.')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      _snack('Σφάλμα: $e');
    }
  }

  // -------------------- report message --------------------
  Future<void> _reportMessage({
    required String messageId,
    required String messageText,
  }) async {
    final otherUid = _otherUid;
    if (otherUid == null || otherUid.isEmpty) return;

    final res = await _showReportDialog(context);
    if (res == null) return;

    try {
      await _reportRepo.reportMessage(
        reportedUid: otherUid,
        chatId: widget.chatId,
        messageId: messageId,
        messageSnippet:
        messageText.length > 120 ? messageText.substring(0, 120) : messageText,
        reason: res.reason,
        details: res.details,
      );

      if (!mounted) return;
      _snack(AppLocalizations.of(context)!.reportSent);
    } catch (e) {
      if (!mounted) return;
      _snack(_friendlyReportError(e));
    }
  }

  // -------------------- emoji reactions --------------------
  static const _kReactionEmojis = ['❤️', '👍', '😂', '😮', '😢', '🔥'];

  Future<void> _toggleReaction(
      String chatId, String messageId, String emoji) async {
    try {
      final docSnap =
          await LocalStore.instance.get('chat_messages_$chatId', messageId);
      final data = docSnap.data() ?? {};
      final reactions =
          Map<String, dynamic>.from(data['reactions'] as Map? ?? {});
      final users = List<String>.from(reactions[emoji] as List? ?? []);
      if (users.contains(_uid)) {
        users.remove(_uid);
      } else {
        users.add(_uid);
      }
      if (users.isEmpty) {
        reactions.remove(emoji);
      } else {
        reactions[emoji] = users;
      }
      await LocalStore.instance.set(
        'chat_messages_$chatId',
        messageId,
        {'reactions': reactions},
        merge: true,
      );
    } catch (_) {}
  }

  // -------------------- UI --------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'report_user') {
                await _reportUserFromAppBar();
              } else if (v == 'block_user') {
                await _blockUserFromAppBar();
              }
            },
            itemBuilder: (ctx) => [
              PopupMenuItem(
                value: 'report_user',
                child: Text(AppLocalizations.of(ctx)!.reportUserAction),
              ),
              const PopupMenuItem(
                value: 'block_user',
                child: Text('Αποκλεισμός χρήστη'),
              ),
            ],
          ),
        ],
        title: Builder(
          builder: (context) {
            final l10n = AppLocalizations.of(context)!;
            final otherUser = _otherUserData;

            final nickname = s(otherUser?['nickname']);
            final email = s(otherUser?['email']);
            final title = nickname.isNotEmpty
                ? nickname
                : (email.isNotEmpty
                    ? email
                    : (widget.otherName?.isNotEmpty == true
                        ? widget.otherName!
                        : 'Chat'));

            final statusText = lastSeenText(otherUser, l10n);
            final dotColor = presenceColor(otherUser);

            return Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 16)),
                    Text(
                      _otherIsTyping ? l10n.chatTyping : statusText,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                setState(() => _refreshKey++);
                await Future.delayed(const Duration(milliseconds: 300));
              },
              child: StreamBuilder<LocalQuerySnapshot>(
              key: ValueKey(_refreshKey),
              stream: _repo.messages(widget.chatId, limit: _msgLimit),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                // Track whether there are likely more older messages to fetch on scroll.
                if (snap.data!.docs.length < _msgLimit) {
                  _msgHasMoreLikely = false;
                } else {
                  _msgHasMoreLikely = true;
                }

                // ✅ Mark seen once when messages first load
                if (!_didInitialMarkSeen) {
                  _didInitialMarkSeen = true;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _markInboxSeen();
                    _repo.markSeen(widget.chatId);

                    // ✅ extra safety: αν άνοιξες chat από notif
                    NotificationService.cancelChat(widget.chatId);
                  });
                }

                // Sort ascending by createdAt so the rendering (date headers,
                // "previous" lookups) keeps working unchanged.
                final ascending = [...snap.data!.docs]..sort((a, b) {
                  final aTs = (a.data()?['createdAt'] ?? '').toString();
                  final bTs = (b.data()?['createdAt'] ?? '').toString();
                  return aTs.compareTo(bTs);
                });

                // hide deleted-for-me
                final filtered = ascending.where((d) {
                  final data = d.data() ?? {};
                  final del = asMap(data['deletedFor']);
                  return del[_uid] != true;
                }).toList();

                // Index of the last message I sent (ascending list)
                final lastMyMsgIndex = filtered.lastIndexWhere(
                    (d) => (d.data()?['from'] ?? '') == _uid);

                return GestureDetector(
                  onTap: () {
                    if (_showQuickReplies) {
                      setState(() => _showQuickReplies = false);
                    }
                  },
                  child: ListView.builder(
                  controller: _scroll,
                  reverse: true,
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final l10n = AppLocalizations.of(context)!;
                    // επειδή reverse:true, παίρνουμε από το τέλος
                    final index = filtered.length - 1 - i;

                    final doc = filtered[index];
                    final msg = doc.data() ?? {};
                    final messageId = doc.id;

                    final isMe = (msg['from'] == _uid);
                    final text = s(msg['text']);
                    final isEdited = (msg['isEdited'] ?? false) == true;

                    final tsStr = msg['createdAt'] as String?;
                    final tsDate = tsStr != null ? DateTime.tryParse(tsStr) : null;
                    final timeText = tsDate != null ? formatMsgTime(tsDate) : '';
                    final msgDate = tsDate?.toLocal();

                    // date header logic
                    DateTime? prevDate;
                    if (index > 0) {
                      final prevMsg = filtered[index - 1].data() ?? {};
                      final prevTsStr = prevMsg['createdAt'] as String?;
                      if (prevTsStr != null) {
                        prevDate = DateTime.tryParse(prevTsStr)?.toLocal();
                      }
                    }

                    final showDayHeader = msgDate != null &&
                        (prevDate == null ||
                            prevDate.year != msgDate.year ||
                            prevDate.month != msgDate.month ||
                            prevDate.day != msgDate.day);

                    return Column(
                      children: [
                        if (showDayHeader)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.06),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                formatDayHeader(msgDate, l10n),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        Align(
                          alignment:
                          isMe ? Alignment.centerRight : Alignment.centerLeft,
                          child: GestureDetector(
                            onLongPress: () async {
                              if (isMe) {
                                final action =
                                    await showModalBottomSheet<String>(
                                  context: context,
                                  builder: (_) => SafeArea(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 12),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceEvenly,
                                            children: _kReactionEmojis
                                                .map((emoji) => GestureDetector(
                                                      onTap: () {
                                                        Navigator.pop(context,
                                                            'react_$emoji');
                                                      },
                                                      child: Container(
                                                        width: 44,
                                                        height: 44,
                                                        decoration:
                                                            BoxDecoration(
                                                          color: const Color(
                                                              0xFFFDECEA),
                                                          shape:
                                                              BoxShape.circle,
                                                          border: Border.all(
                                                              color: const Color(
                                                                  0xFFE7E5E4)),
                                                        ),
                                                        child: Center(
                                                            child: Text(emoji,
                                                                style: const TextStyle(
                                                                    fontSize:
                                                                        22))),
                                                      ),
                                                    ))
                                                .toList(),
                                          ),
                                        ),
                                        const Divider(height: 1),
                                        ListTile(
                                          leading: const Icon(Icons.more_horiz),
                                          title: const Text(
                                              'Επεξεργασία / Διαγραφή'),
                                          onTap: () => Navigator.pop(
                                              context, 'more'),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                                if (!mounted) return;
                                if (action != null &&
                                    action.startsWith('react_')) {
                                  final emoji = action.substring(6);
                                  await _toggleReaction(
                                      widget.chatId, messageId, emoji);
                                } else if (action == 'more') {
                                  await _showMessageActions(
                                      isMe: isMe,
                                      messageId: messageId,
                                      currentText: text);
                                }
                                return;
                              }

                              final l10n = AppLocalizations.of(context)!;
                              final action = await showModalBottomSheet<String>(
                                context: context,
                                builder: (_) => SafeArea(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 12),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceEvenly,
                                          children: _kReactionEmojis
                                              .map((emoji) => GestureDetector(
                                                    onTap: () {
                                                      Navigator.pop(context);
                                                      _toggleReaction(
                                                          widget.chatId,
                                                          messageId,
                                                          emoji);
                                                    },
                                                    child: Container(
                                                      width: 44,
                                                      height: 44,
                                                      decoration: BoxDecoration(
                                                        color: const Color(
                                                            0xFFFDECEA),
                                                        shape: BoxShape.circle,
                                                        border: Border.all(
                                                            color: const Color(
                                                                0xFFE7E5E4)),
                                                      ),
                                                      child: Center(
                                                          child: Text(emoji,
                                                              style: const TextStyle(
                                                                  fontSize:
                                                                      22))),
                                                    ),
                                                  ))
                                              .toList(),
                                        ),
                                      ),
                                      const Divider(height: 1),
                                      ListTile(
                                        leading:
                                            const Icon(Icons.delete_outline),
                                        title: Text(l10n.msgDeleteForMe),
                                        onTap: () => Navigator.pop(
                                            context, 'delete_me'),
                                      ),
                                      ListTile(
                                        leading: const Icon(Icons.report),
                                        title: Text(l10n.msgReportMessage),
                                        onTap: () =>
                                            Navigator.pop(context, 'report'),
                                      ),
                                      ListTile(
                                        leading: const Icon(Icons.close),
                                        title: Text(l10n.cancel),
                                        onTap: () =>
                                            Navigator.pop(context, null),
                                      ),
                                    ],
                                  ),
                                ),
                              );

                              if (!mounted) return;

                              if (action == 'delete_me') {
                                await _repo.deleteMessageForMe(widget.chatId, messageId);
                                return;
                              }

                              if (action == 'report') {
                                await _reportMessage(
                                  messageId: messageId,
                                  messageText: text,
                                );
                              }
                            },
                            child: Container(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              padding: const EdgeInsets.all(12),
                              constraints: BoxConstraints(
                                maxWidth:
                                MediaQuery.of(context).size.width * 0.78,
                              ),
                              decoration: BoxDecoration(
                                color: isMe ? const Color(0xFFC8524A) : Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: isMe ? null : Border.all(color: const Color(0xFFE7E5E4), width: 1.5),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    text,
                                    style: TextStyle(
                                      color: isMe ? Colors.white : Colors.black,
                                      height: 1.25,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      if (isEdited)
                                        Text(
                                          'edited',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: isMe
                                                ? Colors.white70
                                                : Colors.black54,
                                          ),
                                        ),
                                      if (isEdited) const SizedBox(width: 8),
                                      Text(
                                        timeText,
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: isMe
                                              ? Colors.white70
                                              : Colors.black54,
                                        ),
                                      ),
                                      // Read receipt — only on the last message I sent
                                      if (isMe && index == lastMyMsgIndex) ...[
                                        const SizedBox(width: 4),
                                        Icon(
                                          _seenByOther
                                              ? Icons.done_all
                                              : Icons.done,
                                          size: 13,
                                          color: _seenByOther
                                              ? Colors.white
                                              : Colors.white54,
                                        ),
                                      ],
                                    ],
                                  ),
                                  // Reactions display
                                  Builder(builder: (context) {
                                    final reactionsRaw = msg['reactions'];
                                    if (reactionsRaw is! Map ||
                                        reactionsRaw.isEmpty) {
                                      return const SizedBox.shrink();
                                    }
                                    final reactions =
                                        Map<String, dynamic>.from(
                                            reactionsRaw);
                                    return Padding(
                                      padding:
                                          const EdgeInsets.only(top: 4),
                                      child: Wrap(
                                        spacing: 4,
                                        children:
                                            reactions.entries.map((e) {
                                          final emoji = e.key;
                                          final users = List<String>.from(
                                              e.value as List? ?? []);
                                          if (users.isEmpty) {
                                            return const SizedBox.shrink();
                                          }
                                          final iMine =
                                              users.contains(_uid);
                                          return GestureDetector(
                                            onTap: () => _toggleReaction(
                                                widget.chatId,
                                                messageId,
                                                emoji),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 6,
                                                      vertical: 2),
                                              decoration: BoxDecoration(
                                                color: iMine
                                                    ? const Color(0xFFC8524A)
                                                        .withValues(alpha: 0.15)
                                                    : Colors.black
                                                        .withValues(alpha: 0.06),
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        999),
                                                border: Border.all(
                                                  color: iMine
                                                      ? const Color(
                                                              0xFFC8524A)
                                                          .withValues(alpha: 0.4)
                                                      : Colors.transparent,
                                                ),
                                              ),
                                              child: Text(
                                                '$emoji ${users.length}',
                                                style: const TextStyle(
                                                    fontSize: 12),
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                  ),
                );
              },
            ),
            ),
          ),

          // Typing indicator
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: _otherIsTyping
                ? Padding(
                    key: const ValueKey('typing'),
                    padding: const EdgeInsets.only(left: 16, bottom: 6),
                    child: Row(
                      children: [
                        const _TypingDots(),
                        const SizedBox(width: 8),
                        Text(
                          'Πληκτρολογεί...',
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            color: AppColors.sub,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(key: ValueKey('no-typing')),
          ),

          // Quick replies panel
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            child: _showQuickReplies
                ? Container(
                    color: AppColors.surface,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Divider(height: 1),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                          child: Text(
                            '⚡ Γρήγορες απαντήσεις',
                            style: GoogleFonts.dmSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.sub,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 120,
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                            itemCount: _quickReplies.length,
                            separatorBuilder: (ctx, idx) =>
                                const SizedBox(height: 6),
                            itemBuilder: (_, i) => GestureDetector(
                              onTap: () {
                                _controller.text = _quickReplies[i];
                                _controller.selection =
                                    TextSelection.fromPosition(
                                  TextPosition(
                                      offset: _controller.text.length),
                                );
                                setState(() => _showQuickReplies = false);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFDECEA),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      color: const Color(0xFFE7E5E4)),
                                ),
                                child: Text(
                                  _quickReplies[i],
                                  style: GoogleFonts.dmSans(
                                      fontSize: 13, color: AppColors.text),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),

          // ✅ input
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.flash_on_rounded,
                      color: _showQuickReplies
                          ? AppColors.primary
                          : AppColors.sub,
                      size: 22,
                    ),
                    onPressed: () =>
                        setState(() => _showQuickReplies = !_showQuickReplies),
                    tooltip: 'Γρήγορες απαντήσεις',
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints(minWidth: 36, minHeight: 36),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      textInputAction: TextInputAction.newline,
                      textCapitalization: TextCapitalization.sentences,
                      maxLines: 5,
                      minLines: 1,
                      onTap: _markInboxSeen,
                      decoration: InputDecoration(
                        hintText: AppLocalizations.of(context)!.chatMessageHint,
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFFC8524A),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white),
                      onPressed: _send,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// -------------------- Typing Dots --------------------

class _TypingDots extends StatefulWidget {
  const _TypingDots();

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final delay = i / 3;
            final t = ((_ctrl.value - delay + 1) % 1);
            final scale = t < 0.5 ? 1.0 + t * 0.6 : 1.6 - (t - 0.5) * 1.2;
            return Transform.scale(
              scale: scale.clamp(1.0, 1.6),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.sub,
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

// -------------------- Helpers --------------------

class _ReportResult {
  final String reason;
  final String details;
  _ReportResult(this.reason, this.details);
}

String lastSeenText(Map<String, dynamic>? userData, AppLocalizations l10n) {
  final presence = asMap(userData?['presence']);
  final ts = presence['lastActiveAt'];

  DateTime? last;
  if (ts is String) last = DateTime.tryParse(ts);

  if (last == null) return l10n.lastSeenOffline;

  final diff = DateTime.now().difference(last);

  if (diff.inSeconds < 60) return l10n.lastSeenJustNow;
  if (diff.inMinutes < 60) return l10n.lastSeenMinutes(diff.inMinutes);
  if (diff.inHours < 24) return l10n.lastSeenHours(diff.inHours);
  return l10n.lastSeenDays(diff.inDays);
}


String formatMsgTime(DateTime dt) {
  return DateFormat('HH:mm').format(dt.toLocal());
}

String formatDayHeader(DateTime d, AppLocalizations l10n) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(d.year, d.month, d.day);

  if (day == today) return l10n.chatToday;
  if (day == today.subtract(const Duration(days: 1))) return l10n.chatYesterday;
  return DateFormat('dd/MM/yyyy').format(day);
}