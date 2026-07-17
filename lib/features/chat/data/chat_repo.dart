import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ergasiagr/services/local/local_auth_service.dart';
import 'package:ergasiagr/services/local/local_store.dart';

class ChatRepo {
  static const List<String> kTraitKeys = [
    'politeness',
    'respect',
    'serious',
    'communication',
  ];

  String get uid => LocalAuthService.instance.currentUser!.uid;

  List<String> _membersFrom(dynamic m) {
    if (m is List) {
      return m
          .map((e) => (e ?? '').toString())
          .where((x) => x.isNotEmpty)
          .toList();
    }
    if (m is Map) {
      return m.keys.map((e) => e.toString()).where((k) => k.isNotEmpty).toList();
    }
    return <String>[];
  }

  // -------------------- Ratings --------------------
  Future<bool> hasRatedChat(String chatId) async {
    try {
      final id = '${uid}_$chatId';
      final doc = await LocalStore.instance.get('ratings', id);
      return doc.exists;
    } catch (_) {
      return false;
    }
  }

  Future<void> submitTraitRating({
    required String chatId,
    required String toUid,
    required Map<String, int> traits,
  }) async {
    for (final key in kTraitKeys) {
      final v = traits[key];
      if (v == null || v < 0 || v > 2) {
        throw Exception('Invalid trait value for $key');
      }
    }

    final ratingId = '${uid}_$chatId';
    final existing = await LocalStore.instance.get('ratings', ratingId);
    if (existing.exists) return;

    await LocalStore.instance.set('ratings', ratingId, {
      'fromUid': uid,
      'toUid': toUid,
      'chatId': chatId,
      'traits': traits,
      'createdAt': DateTime.now().toIso8601String(),
    });

    try {
      await _recalculateRating(toUid);
    } catch (_) {}
  }

  Future<void> _recalculateRating(String toUid) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('ratings')
        .where('toUid', isEqualTo: toUid)
        .get();

    if (snapshot.docs.isEmpty) return;

    double total = 0;
    for (final doc in snapshot.docs) {
      final data = doc.data();
      final traitsRaw = data['traits'];
      if (traitsRaw is! Map) continue;
      final traits = traitsRaw.cast<String, dynamic>();
      int sum = 0;
      for (final key in kTraitKeys) {
        final v = traits[key];
        if (v is int) sum += v.clamp(0, 2);
      }
      // (sum / 8) * 4 + 1  →  range 1.0 – 5.0
      total += (sum / 8) * 4 + 1;
    }

    double newRating = total / snapshot.docs.length;
    newRating = newRating.clamp(1.0, 5.0);
    // Round to 1 decimal place
    newRating = (newRating * 10).round() / 10;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(toUid)
        .update({'rating': newRating});
  }

  // -------------------- Chat ID --------------------
  String chatIdFor(String otherUid) {
    final a = uid;
    final b = otherUid;
    return (a.compareTo(b) < 0) ? '${a}_$b' : '${b}_$a';
  }

  // -------------------- Streams --------------------
  Stream<LocalDocSnapshot> chatDoc(String chatId) {
    return LocalStore.instance.docStream('chats', chatId);
  }

  Stream<LocalQuerySnapshot> messages(String chatId, {int limit = 50}) {
    return LocalStore.instance.queryStream('chat_messages_$chatId');
  }

  Stream<LocalQuerySnapshot> myInbox() {
    return LocalStore.instance.queryStream(
      'inbox_$uid',
      whereField: 'hasMessages',
      whereValue: true,
    );
  }

  // -------------------- Helpers --------------------
  Future<String> otherUidFromChat(String chatId) async {
    try {
      final doc = await LocalStore.instance.get('chats', chatId);
      final data = doc.data() ?? <String, dynamic>{};
      final members = _membersFrom(data['members']);
      return members.firstWhere((x) => x != uid, orElse: () => '');
    } catch (_) {
      return '';
    }
  }

  Future<void> _upsertMyInbox({
    required String forUid,
    required String chatId,
    required String otherUid,
    required String lastMessage,
    required dynamic lastMessageAt,
    required int unreadCount,
    required bool hasMessages,
    bool hidden = false,
    String otherNickname = '',
  }) async {
    await LocalStore.instance.set('inbox_$forUid', chatId, {
      'chatId': chatId,
      'otherUid': otherUid,
      'otherNickname': otherNickname,
      'lastMessage': lastMessage,
      'lastMessageAt': lastMessageAt,
      'unreadCount': unreadCount,
      'hidden': hidden,
      'hasMessages': hasMessages,
    }, merge: true);
  }

  // Ενημερώνει το inbox του παραλήπτη — αυξάνει το unreadCount κατά 1.
  Future<void> _upsertOtherInbox({
    required String chatId,
    required String otherUid,
    required String lastMessage,
    required String lastMessageAt,
    String senderNickname = '',
  }) async {
    await FirebaseFirestore.instance
        .collection('inbox_$otherUid')
        .doc(chatId)
        .set({
      'chatId': chatId,
      'otherUid': uid,
      'otherNickname': senderNickname,
      'lastMessage': lastMessage,
      'lastMessageAt': lastMessageAt,
      'hasMessages': true,
      'hidden': false,
      'unreadCount': FieldValue.increment(1),
    }, SetOptions(merge: true));
  }

  // -------------------- Typing --------------------
  Future<void> setTyping(String chatId, bool isTyping) async {
    try {
      await LocalStore.instance.update('chats', chatId, {
        'typing.$uid': isTyping,
      });
    } catch (_) {}
  }

  // -------------------- Create/Get chat --------------------
  Future<String> getOrCreateChat(String otherUid) async {
    final me = LocalAuthService.instance.currentUser?.uid;
    if (me == null) throw Exception('Not signed in');

    final other = otherUid.trim();
    if (other.isEmpty) throw Exception('otherUid empty');
    if (other == me) throw Exception('otherUid == me');

    final chatId = (me.compareTo(other) < 0) ? '${me}_$other' : '${other}_$me';

    final existing = await LocalStore.instance.get('chats', chatId);
    if (!existing.exists) {
      await LocalStore.instance.set('chats', chatId, {
        'members': [me, other],
        'hasMessages': false,
        'lastMessage': '',
        'lastMessageAt': null,
        'hiddenFor': {me: false, other: false},
        'seen': {me: true, other: true},
        'typing': {me: false, other: false},
      });
    }

    return chatId;
  }

  // -------------------- Send TEXT --------------------
  Future<void> sendMessage(String chatId, String text) async {
    if (LocalAuthService.instance.currentUser == null) throw Exception('Not signed in');
    final myUid = uid; // capture before any async gap to avoid race with sign-out

    final t = text.trim();
    if (t.isEmpty) return;

    final otherUid = await otherUidFromChat(chatId);
    if (otherUid.isEmpty) return;

    // Fetch both nicknames: other's for my inbox, mine for the other inbox
    String otherNickname = '';
    String myNickname = '';
    try {
      final results = await Future.wait([
        FirebaseFirestore.instance.collection('users').doc(otherUid).get(),
        FirebaseFirestore.instance.collection('users').doc(myUid).get(),
      ]);
      otherNickname = (results[0].data()?['nickname'] as String?) ?? '';
      myNickname = (results[1].data()?['nickname'] as String?) ?? '';
    } catch (_) {}

    final now = DateTime.now().toIso8601String();

    await LocalStore.instance.add('chat_messages_$chatId', {
      'type': 'text',
      'from': myUid,
      'text': t,
      'createdAt': now,
      'deletedFor': {myUid: false, otherUid: false},
    });

    await LocalStore.instance.set('chats', chatId, {
      'members': [myUid, otherUid],
      'hasMessages': true,
      'lastMessage': t,
      'lastMessageAt': now,
      'seen.$myUid': true,
      'seen.$otherUid': false,
    }, merge: true);

    await _upsertMyInbox(
      forUid: myUid,
      chatId: chatId,
      otherUid: otherUid,
      otherNickname: otherNickname,
      lastMessage: t,
      lastMessageAt: now,
      unreadCount: 0,
      hidden: false,
      hasMessages: true,
    );

    // Ενημερώνει το inbox του παραλήπτη (+1 unread)
    await _upsertOtherInbox(
      chatId: chatId,
      otherUid: otherUid,
      lastMessage: t,
      lastMessageAt: now,
      senderNickname: myNickname,
    );

  }

  // -------------------- Seen / unread reset --------------------
  Future<void> markSeen(String chatId) async {
    await LocalStore.instance.set('inbox_$uid', chatId, {
      'unreadCount': 0,
      'hidden': false,
      'lastSeenAt': DateTime.now().toIso8601String(),
    }, merge: true);

    try {
      await LocalStore.instance.update('chats', chatId, {
        'seen.$uid': true,
      });
    } catch (_) {}
  }

  // -------------------- Delete chat (soft) --------------------
  Future<void> deleteChatForMe(String chatId) async {
    await LocalStore.instance.set('inbox_$uid', chatId, {
      'hidden': true,
      'unreadCount': 0,
    }, merge: true);

    try {
      await LocalStore.instance.update('chats', chatId, {
        'hiddenFor.$uid': true,
        'seen.$uid': true,
      });
    } catch (_) {}
  }

  // -------------------- Delete chat (hard) --------------------
  Future<void> deleteChatForAll(String chatId) async {
    final me = uid;

    // Fetch the chat doc first so we know all members
    List<String> members = [me];
    try {
      final chatDoc = await LocalStore.instance.get('chats', chatId);
      if (chatDoc.exists) {
        members = _membersFrom(chatDoc.data()?['members']);
        if (members.isEmpty) members = [me];
      }
    } catch (_) {}

    // Paginated batch-delete of all messages (avoids OOM on large chats)
    DocumentSnapshot? lastDoc;
    while (true) {
      var q = FirebaseFirestore.instance
          .collection('chat_messages_$chatId')
          .limit(400);
      if (lastDoc != null) q = q.startAfterDocument(lastDoc);
      final snap = await q.get();
      if (snap.docs.isEmpty) break;

      final batch = FirebaseFirestore.instance.batch();
      for (final doc in snap.docs) { batch.delete(doc.reference); }
      await batch.commit();

      if (snap.docs.length < 400) break;
      lastDoc = snap.docs.last;
    }

    // Delete the chat doc
    await FirebaseFirestore.instance
        .collection('chats')
        .doc(chatId)
        .delete();

    // Hide inbox entry for all members
    for (final memberUid in members) {
      try {
        await FirebaseFirestore.instance
            .collection('inbox_$memberUid')
            .doc(chatId)
            .set({
          'hidden': true,
          'hasMessages': false,
          'unreadCount': 0,
        }, SetOptions(merge: true));
      } catch (_) {}
    }
  }

  // -------------------- Delete message --------------------
  Future<void> deleteMessageForMe(String chatId, String messageId) async {
    await LocalStore.instance.set('chat_messages_$chatId', messageId, {
      'deletedFor': {uid: true},
    }, merge: true);
  }

  Future<void> deleteMessageForAll(String chatId, String messageId) async {
    final currentUid = LocalAuthService.instance.currentUser?.uid ?? '';
    if (currentUid.isEmpty) return;

    final doc = await LocalStore.instance.get('chat_messages_$chatId', messageId);
    if (!doc.exists) return;

    final data = doc.data() ?? <String, dynamic>{};
    if ((data['from'] ?? '') != currentUid) return;

    // Delete the message
    await LocalStore.instance.delete('chat_messages_$chatId', messageId);

    // Check if this was the last message and update chat doc preview
    try {
      final remaining = await FirebaseFirestore.instance
          .collection('chat_messages_$chatId')
          .orderBy('createdAt', descending: true)
          .limit(1)
          .get();

      final latest = remaining.docs.isEmpty ? null : remaining.docs.first.data();

      final Map<String, dynamic> chatUpdate;
      if (latest == null) {
        // No messages left — clear the preview
        chatUpdate = {'lastMessage': '', 'hasMessages': false};
      } else {
        // Update preview to the new latest message
        chatUpdate = {
          'lastMessage': latest['text'] ?? '',
          'lastMessageAt': latest['createdAt'],
        };
      }

      await LocalStore.instance.update('chats', chatId, chatUpdate);

      // Also update inbox docs for both users so the chats list preview is fresh
      final otherUid = await otherUidFromChat(chatId);

      // Sender's inbox: full update (may clear hasMessages when no messages left)
      final myInboxUpdate = latest == null
          ? {'lastMessage': '', 'hasMessages': false}
          : {'lastMessage': latest['text'] ?? '', 'lastMessageAt': latest['createdAt']};

      // Receiver's inbox: update preview; clear hasMessages too when chat is now empty
      final otherInboxUpdate = latest == null
          ? {'lastMessage': '', 'hasMessages': false}
          : {'lastMessage': latest['text'] ?? '', 'lastMessageAt': latest['createdAt']};

      if (currentUid.isNotEmpty) {
        await LocalStore.instance.update('inbox_$currentUid', chatId, myInboxUpdate);
      }
      if (otherUid.isNotEmpty) {
        await LocalStore.instance.update('inbox_$otherUid', chatId, otherInboxUpdate);
      }
    } catch (_) {}
  }

  // -------------------- Edit Message --------------------
  Future<void> editMessage(
    String chatId,
    String messageId,
    String newText,
  ) async {
    final nt = newText.trim();
    if (nt.isEmpty) return;

    final doc = await LocalStore.instance.get('chat_messages_$chatId', messageId);
    if (!doc.exists) return;

    final data = doc.data() ?? <String, dynamic>{};
    if ((data['from'] ?? '') != uid) return;

    await LocalStore.instance.set('chat_messages_$chatId', messageId, {
      'text': nt,
      'editedAt': DateTime.now().toIso8601String(),
      'isEdited': true,
    }, merge: true);
  }

  // -------------------- Unhide chat (undo hide) --------------------
  Future<void> unhideChat(String chatId) async {
    final uid = LocalAuthService.instance.currentUser?.uid ?? '';
    if (uid.isEmpty) return;
    // Restore inbox entry
    await LocalStore.instance.update('inbox_$uid', chatId, {'hidden': false});
    // Also clear the hiddenFor flag in the chats doc (mirrors what deleteChatForMe sets)
    await LocalStore.instance.update('chats', chatId, {'hiddenFor.$uid': false});
  }

  Future<int> rebuildMyInboxFromChats({bool hideEmpty = true}) async => 0;
  Future<int> hideAllMyInboxChats() async => 0;
}
