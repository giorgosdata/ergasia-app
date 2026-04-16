import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserRepo {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  Future<void> updateUser(Map<String, dynamic> data) async {
    final uid = _auth.currentUser!.uid;
    await _db.collection('users').doc(uid).set(data, SetOptions(merge: true));
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> userStream() {
    final uid = _auth.currentUser!.uid;
    return _db.collection('users').doc(uid).snapshots();
  }

  Future<void> updateMyProfileEverywhere({
    String? nickname,
    String? avatar,
  }) async {
    final myUid = _auth.currentUser!.uid;

    final data = <String, dynamic>{};
    if (nickname != null) data['nickname'] = nickname;
    if (avatar != null) data['avatar'] = avatar;

    await _db.collection('users').doc(myUid).set(data, SetOptions(merge: true));

    final chats = await _db
        .collection('chats')
        .where('members', arrayContains: myUid)
        .get();

    final batch = _db.batch();

    for (final c in chats.docs) {
      final ref = c.reference;
      if (nickname != null) {
        batch.update(ref, {'memberMeta.$myUid.nickname': nickname});
      }
      if (avatar != null) {
        batch.update(ref, {'memberMeta.$myUid.avatar': avatar});
      }
    }

    await batch.commit();
  }
}
