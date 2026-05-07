import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:mixalis_app/features/chat/data/chat_repo.dart';
import 'package:mixalis_app/features/report/report_repo.dart';
import 'package:mixalis_app/l10n/app_localizations.dart';

// ✅ NEW: local notifications (για να σβήνει το dropdown notification)
import 'package:mixalis_app/services/notification_services.dart';

Map<String, dynamic> asMap(dynamic v) {
  if (v is Map) return Map<String, dynamic>.from(v);
  return <String, dynamic>{};
}

String s(dynamic v) => (v ?? '').toString();

class ChatRoomScreen extends StatefulWidget {
  final String chatId;
  const ChatRoomScreen({super.key, required this.chatId});

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen>
    with WidgetsBindingObserver {
  final FocusNode _focusNode = FocusNode();
  final _repo = ChatRepo();
  final _reportRepo = ReportRepo();

  final _controller = TextEditingController();
  final _uid = FirebaseAuth.instance.currentUser!.uid;

  Timer? _typingTimer;
  String? _otherUid;

  // ✅ Scroll to bottom/newest
  final ScrollController _scroll = ScrollController();

  bool _didInitialMarkSeen = false;
  int _refreshKey = 0;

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
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('inbox')
          .doc(widget.chatId)
          .set({
        'unreadCount': 0,
        'hidden': false,
        'hasMessages': true,
        'lastSeenAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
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
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    _controller.clear();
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
    if (e is FirebaseException) {
      if (e.code == 'already-exists') {
        return l10n.errAlreadyReported;
      }
      if (e.code == 'resource-exhausted') {
        return l10n.errReportLimit;
      }
      if (e.code == 'permission-denied') {
        return l10n.errPermissionDenied;
      }
    }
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

      final newText = ctrl.text.trim();
      if (saved == true && newText.isNotEmpty && newText != currentText) {
        await _repo.editMessage(widget.chatId, messageId, newText);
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

  // -------------------- UI --------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'report_user') {
                await _reportUserFromAppBar();
              }
            },
            itemBuilder: (ctx) => [
              PopupMenuItem(
                value: 'report_user',
                child: Text(AppLocalizations.of(ctx)!.reportUserAction),
              ),
            ],
          ),
        ],
        title: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('chats')
              .doc(widget.chatId)
              .snapshots(),
          builder: (context, chatSnap) {
            final chatData = chatSnap.data?.data();
            if (chatData == null) return const Text('Chat');

            final members = List<String>.from(chatData['members'] ?? []);
            final otherUid =
            members.firstWhere((x) => x != _uid, orElse: () => '');

            if (otherUid.isNotEmpty && _otherUid != otherUid) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) setState(() => _otherUid = otherUid);
              });
            }

            final typingMap = asMap(chatData['typing']);
            final otherTyping = (typingMap[otherUid] == true);

            return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(otherUid)
                  .snapshots(),
              builder: (context, userSnap) {
                final l10n = AppLocalizations.of(context)!;
                final otherUser = userSnap.data?.data();

                final nickname = s(otherUser?['nickname']);
                final email = s(otherUser?['email']);
                final title = nickname.isNotEmpty
                    ? nickname
                    : (email.isNotEmpty ? email : 'User');

                // Presence lives in its own top-level `presence/{uid}`
                // collection (split out so user profile docs don't churn
                // on every 10s presence write). We layer the live presence
                // into a synthetic { 'presence': data } map so the existing
                // presenceColor()/lastSeenText() helpers keep working.
                return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                  stream: FirebaseFirestore.instance
                      .collection('presence')
                      .doc(otherUid)
                      .snapshots(),
                  builder: (context, presenceSnap) {
                    final presenceData = presenceSnap.data?.data();
                    final mergedForHelpers = <String, dynamic>{
                      ...?otherUser,
                      if (presenceData != null) 'presence': presenceData,
                    };

                    final statusText = lastSeenText(mergedForHelpers, l10n);
                    final dotColor = presenceColor(mergedForHelpers);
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
                              otherTyping ? l10n.chatTyping : statusText,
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
                );
              },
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
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              key: ValueKey(_refreshKey),
              stream: _repo.messages(widget.chatId, limit: _msgLimit),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                // Stream returns descending (newest first); track whether
                // there are likely more older messages to fetch on scroll.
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

                // Stream is descending — reverse to chronological order so
                // the rest of the rendering logic (date headers, "previous"
                // lookups) keeps working unchanged.
                final ascending = snap.data!.docs.reversed.toList();

                // hide deleted-for-me
                final filtered = ascending.where((d) {
                  final data = d.data();
                  final del = asMap(data['deletedFor']);
                  return del[_uid] != true;
                }).toList();

                return ListView.builder(
                  controller: _scroll,
                  reverse: true,
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final l10n = AppLocalizations.of(context)!;
                    // επειδή reverse:true, παίρνουμε από το τέλος
                    final index = filtered.length - 1 - i;

                    final doc = filtered[index];
                    final msg = doc.data();
                    final messageId = doc.id;

                    final isMe = (msg['from'] == _uid);
                    final text = s(msg['text']);
                    final isEdited = (msg['isEdited'] ?? false) == true;

                    final ts = msg['createdAt'];
                    final timeText = ts is Timestamp ? formatMsgTime(ts) : '';

                    final msgDate = ts is Timestamp ? ts.toDate().toLocal() : null;

                    // date header logic
                    DateTime? prevDate;
                    if (index > 0) {
                      final prevMsg = filtered[index - 1].data();
                      final prevTs = prevMsg['createdAt'];
                      if (prevTs is Timestamp) {
                        prevDate = prevTs.toDate().toLocal();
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
                                await _showMessageActions(
                                  isMe: isMe,
                                  messageId: messageId,
                                  currentText: text,
                                );
                                return;
                              }

                              final l10n = AppLocalizations.of(context)!;
                              final action = await showModalBottomSheet<String>(
                                context: context,
                                builder: (_) => SafeArea(
                                  child: Wrap(
                                    children: [
                                      ListTile(
                                        leading: const Icon(Icons.delete_outline),
                                        title: Text(l10n.msgDeleteForMe),
                                        onTap: () =>
                                            Navigator.pop(context, 'delete_me'),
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
                                color: isMe ? Colors.blue : Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(14),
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
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
            ),
          ),

          // ✅ input
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
              child: Row(
                children: [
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
                      color: Colors.blue,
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
  if (ts is Timestamp) last = ts.toDate();

  if (last == null) return l10n.lastSeenOffline;

  final diff = DateTime.now().difference(last);

  if (diff.inSeconds < 60) return l10n.lastSeenJustNow;
  if (diff.inMinutes < 60) return l10n.lastSeenMinutes(diff.inMinutes);
  if (diff.inHours < 24) return l10n.lastSeenHours(diff.inHours);
  return l10n.lastSeenDays(diff.inDays);
}

Color presenceColor(Map<String, dynamic>? userData) {
  final presence = asMap(userData?['presence']);
  final state = s(presence['state']);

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

String formatMsgTime(Timestamp ts) {
  return DateFormat('HH:mm').format(ts.toDate().toLocal());
}

String formatDayHeader(DateTime d, AppLocalizations l10n) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(d.year, d.month, d.day);

  if (day == today) return l10n.chatToday;
  if (day == today.subtract(const Duration(days: 1))) return l10n.chatYesterday;
  return DateFormat('dd/MM/yyyy').format(day);
}