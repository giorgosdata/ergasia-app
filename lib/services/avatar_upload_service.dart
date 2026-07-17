import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';

class AvatarUploadService {
  static final _storage = FirebaseStorage.instance;
  static final _db = FirebaseFirestore.instance;
  static String get _uid => FirebaseAuth.instance.currentUser?.uid ?? '';

  static Future<String?> upload(ImageSource source) async {
    if (_uid.isEmpty) return null;

    final file = await ImagePicker().pickImage(
      source: source,
      imageQuality: 75,
      maxWidth: 512,
      maxHeight: 512,
    );
    if (file == null) return null;

    final bytes = await file.readAsBytes();
    final ref = _storage.ref('avatars/$_uid.jpg');
    await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
    final url = await ref.getDownloadURL();

    await _db.collection('users').doc(_uid).set(
      {'avatar': url},
      SetOptions(merge: true),
    );

    return url;
  }
}
