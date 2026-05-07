import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mixalis_app/services/participation_service.dart';

class ChatRepo {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // -------------------- Ratings (traits) --------------------
  static const List<String> kTraitKeys = [
    'politeness',
    'respect',
    'serious',
    'communication',
  ];

  String get uid => _auth.currentUser!.uid;

  // -------------------- utils --------------------
  List<String> _membersFrom(dynamic m) {
    if (m is List) {
      return m.map((e) => (e ?? '').toString()).where((x) => x.isNotEmpty).toList();
    }
    if (m is Map) {
      // αν παλιά είχες members σαν map {uid:true}
      final keys = m.keys.map((e) => e.toString()).toList();
      return keys.where((k) => k.isNotEmpty).toList();
    }
    return <String>[];
  }

  // -------------------- Ratings --------------------
  Future<bool> hasRatedChat(String chatId) async {
    try {
      final id = '${uid}_$chatId';
      final doc = await _db.collection('ratings').doc(id).get();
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
    final ratingRef = _db.collection('ratings').doc(ratingId);

    await _db.runTransaction((tx) async {
      final existing = await tx.get(ratingRef);
      if (existing.exists) return;

      tx.set(ratingRef, {
        'fromUid': uid,
        'toUid': toUid,
        'chatId': chatId,
        'traits': traits,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  // -------------------- Chat ID --------------------
  String chatIdFor(String otherUid) {
    final a = uid;
    final b = otherUid;
    return (a.compareTo(b) < 0) ? '${a}_$b' : '${b}_$a';
  }

  // -------------------- Streams --------------------
  Stream<DocumentSnapshot<Map<String, dynamic>>> chatDoc(String chatId) {
    return _db.collection('chats').doc(chatId).snapshots();
  }

  // Returns the most-recent `limit` messages (newest first). The screen
  // reverses them client-side to render in chronological order. Without a
  // limit this stream pulls EVERY message of the chat on every snapshot —
  // a hot chat with thousands of messages would dominate read costs.
  Stream<QuerySnapshot<Map<String, dynamic>>> messages(
    String chatId, {
    int limit = 50,
  }) {
    return _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots();
  }

  // ✅ Inbox stream: δείχνουμε ΜΟΝΟ chats που έχουν πραγματικά μηνύματα
  Stream<QuerySnapshot<Map<String, dynamic>>> myInbox() {
    return _db
        .collection('users')
        .doc(uid)
        .collection('inbox')
        .where('hidden', isEqualTo: false)
        .where('hasMessages', isEqualTo: true)
        .orderBy('lastMessageAt', descending: true)
        .snapshots();
  }

  // -------------------- Helpers --------------------
  Future<String> otherUidFromChat(String chatId) async {
    try {
      final doc = await _db.collection('chats').doc(chatId).get();
      final data = doc.data() ?? <String, dynamic>{};
      final members = _membersFrom(data['members']);
      return members.firstWhere((x) => x != uid, orElse: () => '');
    } catch (_) {
      return '';
    }
  }

  CollectionReference<Map<String, dynamic>> _myInboxRef() =>
      _db.collection('users').doc(uid).collection('inbox');

  Future<void> _upsertMyInbox({
    required String chatId,
    required String otherUid,
    required String lastMessage,
    required Object? lastMessageAt, // Timestamp
    required int unreadCount,
    required bool hasMessages,
    bool hidden = false,
  }) async {
    await _myInboxRef().doc(chatId).set({
      'chatId': chatId,
      'otherUid': otherUid,
      'lastMessage': lastMessage,
      'lastMessageAt': lastMessageAt,
      'unreadCount': unreadCount,
      'hidden': hidden,
      'hasMessages': hasMessages,
    }, SetOptions(merge: true));
  }

  // -------------------- Typing --------------------
  Future<void> setTyping(String chatId, bool isTyping) async {
    try {
      await _db.collection('chats').doc(chatId).update({
        'typing.$uid': isTyping,
      });
    } on FirebaseException catch (e) {
      if (e.code == 'not-found' || e.code == 'permission-denied') return;
      rethrow;
    }
  }

  // -------------------- Create/Get chat (SAFE) --------------------
  Future<String> getOrCreateChat(String otherUid) async {
    final me = _auth.currentUser?.uid;
    if (me == null) throw Exception('Not signed in');

    final other = otherUid.trim();
    if (other.isEmpty) throw Exception('otherUid empty');
    if (other == me) throw Exception('otherUid == me');

    final chatId = (me.compareTo(other) < 0) ? '${me}_$other' : '${other}_$me';
    final ref = _db.collection('chats').doc(chatId);

    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);

      if (!snap.exists) {
        tx.set(ref, {
          'members': [me, other],
          'hasMessages': false,
          'lastMessage': '',
          'lastMessageAt': null,
          'hiddenFor': {me: false, other: false},
          'seen': {me: true, other: true},
          'typing': {me: false, other: false},
        });
        return;
      }

      // ✅ Exists: if members broken, DON'T try to repair here (rules will block)
      final data = snap.data() ?? <String, dynamic>{};
      final members = _membersFrom(data['members']);

      final ok = members.contains(me) && members.contains(other);
      if (!ok) {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'permission-denied',
          message: 'Chat exists but members are invalid (old/broken chat). Needs admin repair.',
        );
      }
    });

    return chatId;
  }

  // -------------------- Send TEXT --------------------
  Future<void> sendMessage(String chatId, String text) async {
    final t = text.trim();
    if (t.isEmpty) return;

    final chatRef = _db.collection('chats').doc(chatId);

    final otherUid = await otherUidFromChat(chatId);
    if (otherUid.isEmpty) return;

    final clientNow = Timestamp.now();

    await chatRef.collection('messages').add({
      'type': 'text',
      'from': uid,
      'text': t,
      'createdAt': clientNow,
      'createdAtServer': FieldValue.serverTimestamp(),
      'deletedFor': {uid: false, otherUid: false},
    });

    await chatRef.set({
      'members': [uid, otherUid],
      'hasMessages': true,
      'hiddenFor.$uid': false,
      'hiddenFor.$otherUid': false,
      'lastMessage': t,
      'lastMessageAt': clientNow,
      'lastMessageAtServer': FieldValue.serverTimestamp(),
      'seen.$uid': true,
      'seen.$otherUid': false,
    }, SetOptions(merge: true));

    await _upsertMyInbox(
      chatId: chatId,
      otherUid: otherUid,
      lastMessage: t,
      lastMessageAt: clientNow,
      unreadCount: 0,
      hidden: false,
      hasMessages: true,
    );

    await ParticipationService.onMessageSent(uid);
  }

  // -------------------- Seen / unread reset --------------------
  Future<void> markSeen(String chatId) async {
    await _myInboxRef().doc(chatId).set({
      'unreadCount': 0,
      'hidden': false,
      'lastSeenAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    try {
      await _db.collection('chats').doc(chatId).update({
        'seen.$uid': true,
      });
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied' || e.code == 'not-found') return;
      rethrow;
    }
  }

  // -------------------- Delete chat (soft) --------------------
  Future<void> deleteChatForMe(String chatId) async {
    await _myInboxRef().doc(chatId).set({
      'hidden': true,
      'unreadCount': 0,
    }, SetOptions(merge: true));

    try {
      await _db.collection('chats').doc(chatId).update({
        'hiddenFor.$uid': true,
        'seen.$uid': true,
      });
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied' || e.code == 'not-found') return;
      rethrow;
    }
  }

  // -------------------- Delete chat (hard) --------------------
  Future<void> deleteChatForAll(String chatId) async {
    final chatRef = _db.collection('chats').doc(chatId);

    // Διαγράφουμε μηνύματα (αν επιτρέπεται από rules)
    try {
      while (true) {
        final snap = await chatRef.collection('messages').limit(200).get();
        if (snap.docs.isEmpty) break;

        final batch = _db.batch();
        for (final d in snap.docs) {
          batch.delete(d.reference);
        }
        await batch.commit();
      }
    } on FirebaseException catch (e) {
      if (e.code != 'permission-denied') rethrow;
    }

    // Προσπαθούμε να διαγράψουμε το chat document
    try {
      await chatRef.delete();
    } on FirebaseException catch (e) {
      if (e.code != 'permission-denied') rethrow;
      // Δεν μπορούμε να διαγράψουμε - δεν κάνουμε τίποτα εδώ
    }

    // Κρύβουμε ΜΟΝΟ το δικό μας inbox (πάντα επιτρεπτό)
    await _myInboxRef().doc(chatId).set(
      {'hidden': true, 'unreadCount': 0},
      SetOptions(merge: true),
    );
  }

  // -------------------- Delete message --------------------
  Future<void> deleteMessageForMe(String chatId, String messageId) async {
    await _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc(messageId)
        .set({
      'deletedFor': {uid: true},
    }, SetOptions(merge: true));
  }

  Future<void> deleteMessageForAll(String chatId, String messageId) async {
    final chatRef = _db.collection('chats').doc(chatId);
    final msgRef = chatRef.collection('messages').doc(messageId);

    final doc = await msgRef.get();
    if (!doc.exists) return;

    final data = doc.data() ?? <String, dynamic>{};
    if ((data['from'] ?? '') != uid) return;

    final lastBefore = await chatRef
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .limit(1)
        .get();

    final wasLast =
        lastBefore.docs.isNotEmpty && lastBefore.docs.first.id == messageId;

    await msgRef.delete();

    if (!wasLast) return;

    final lastAfter = await chatRef
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .limit(1)
        .get();

    if (lastAfter.docs.isEmpty) {
      await chatRef.set({
        'hasMessages': false,
        'lastMessage': '',
        'lastMessageAt': null,
      }, SetOptions(merge: true));
      return;
    }

    final m = lastAfter.docs.first.data();
    final t = (m['text'] ?? '').toString();

    await chatRef.set({
      'hasMessages': true,
      'lastMessage': t,
      'lastMessageAt': m['createdAt'] ?? FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // -------------------- Edit Message --------------------
  Future<void> editMessage(String chatId, String messageId, String newText) async {
    final nt = newText.trim();
    if (nt.isEmpty) return;

    final chatRef = _db.collection('chats').doc(chatId);
    final msgRef = chatRef.collection('messages').doc(messageId);

    final doc = await msgRef.get();
    if (!doc.exists) return;

    final data = doc.data() ?? <String, dynamic>{};
    if ((data['from'] ?? '') != uid) return;

    await msgRef.set({
      'text': nt,
      'editedAt': FieldValue.serverTimestamp(),
      'isEdited': true,
    }, SetOptions(merge: true));

    final last = await chatRef
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .limit(1)
        .get();

    if (last.docs.isEmpty) return;

    if (last.docs.first.id == messageId) {
      await chatRef.set({
        'lastMessage': nt,
        'lastMessageAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  // ============================================================
  // ✅ FIX OLD CHATS: Rebuild inbox from chats membership
  // ============================================================
  Future<int> rebuildMyInboxFromChats({bool hideEmpty = true}) async {
    final chats = await _db
        .collection('chats')
        .where('members', arrayContains: uid)
        .get();

    int wrote = 0;
    WriteBatch batch = _db.batch();
    int ops = 0;

    for (final doc in chats.docs) {
      final chatId = doc.id;
      final data = doc.data();

      final members = _membersFrom(data['members']);
      if (members.length < 2) continue;

      final other = members.firstWhere((x) => x != uid, orElse: () => '');
      if (other.isEmpty) continue;

      final hasMessages = (data['hasMessages'] == true);
      String lastMessage = (data['lastMessage'] ?? '').toString().trim();
      Object? lastMessageAt = data['lastMessageAt'];

      if (hasMessages && lastMessageAt == null) {
        final lastMsgSnap = await _db
            .collection('chats')
            .doc(chatId)
            .collection('messages')
            .orderBy('createdAt', descending: true)
            .limit(1)
            .get();

        if (lastMsgSnap.docs.isNotEmpty) {
          final m = lastMsgSnap.docs.first.data();
          lastMessage = (m['text'] ?? '').toString().trim();
          lastMessageAt = m['createdAt'];
        }
      }

      final isEmptyChat = (!hasMessages) || (lastMessageAt == null);

      if (isEmptyChat) {
        if (hideEmpty) {
          batch.set(_myInboxRef().doc(chatId), {
            'chatId': chatId,
            'otherUid': other,
            'hidden': true,
            'hasMessages': false,
            'unreadCount': 0,
            'lastMessage': lastMessage,
            'lastMessageAt': lastMessageAt,
            'repairedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
          ops++; wrote++;
        }
        continue;
      }

      batch.set(_myInboxRef().doc(chatId), {
        'chatId': chatId,
        'otherUid': other,
        'hidden': false,
        'hasMessages': true,
        'unreadCount': 0,
        'lastMessage': lastMessage.isEmpty ? '—' : lastMessage,
        'lastMessageAt': lastMessageAt,
        'repairedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      ops++; wrote++;

      if (ops >= 400) {
        await batch.commit();
        batch = _db.batch();
        ops = 0;
      }
    }

    if (ops > 0) await batch.commit();
    return wrote;
  }

  // ============================================================
  // ✅ MASS HIDE: “delete” all chats from UI (soft)
  // ============================================================
  Future<int> hideAllMyInboxChats() async {
    final snap = await _myInboxRef().get();

    WriteBatch batch = _db.batch();
    int ops = 0;
    int count = 0;

    for (final d in snap.docs) {
      batch.set(d.reference, {'hidden': true, 'unreadCount': 0}, SetOptions(merge: true));
      ops++; count++;

      if (ops >= 400) {
        await batch.commit();
        batch = _db.batch();
        ops = 0;
      }
    }

    if (ops > 0) await batch.commit();
    return count;
  }
}