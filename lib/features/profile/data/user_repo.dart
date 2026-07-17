import 'package:ergasiagr/services/local/local_auth_service.dart';
import 'package:ergasiagr/services/local/local_store.dart';

class UserRepo {
  Future<void> updateUser(Map<String, dynamic> data) async {
    final uid = LocalAuthService.instance.currentUser!.uid;
    await LocalStore.instance.set('users', uid, data, merge: true);
  }

  Stream<LocalDocSnapshot> userStream() {
    final uid = LocalAuthService.instance.currentUser!.uid;
    return LocalStore.instance.docStream('users', uid);
  }

  Future<void> updateMyProfileEverywhere({
    String? nickname,
    String? avatar,
  }) async {
    final myUid = LocalAuthService.instance.currentUser!.uid;

    final data = <String, dynamic>{};
    if (nickname != null) data['nickname'] = nickname;
    if (avatar != null) data['avatar'] = avatar;

    await LocalStore.instance.set('users', myUid, data, merge: true);

    // Update chat member metadata in local store
    final chats = await LocalStore.instance.query(
      'chats',
      whereField: null,
    );

    for (final c in chats.docs) {
      final chatData = c.data() ?? {};
      final members = chatData['members'];
      bool isMember = false;
      if (members is List) {
        isMember = members.contains(myUid);
      }
      if (!isMember) continue;

      final updates = <String, dynamic>{};
      if (nickname != null) updates['memberMeta.$myUid.nickname'] = nickname;
      if (avatar != null) updates['memberMeta.$myUid.avatar'] = avatar;

      if (updates.isNotEmpty) {
        await LocalStore.instance.update('chats', c.id, updates);
      }
    }
  }
}
