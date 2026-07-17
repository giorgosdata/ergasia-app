import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';

class PortfolioService {
  static final _storage = FirebaseStorage.instance;
  static final _db = FirebaseFirestore.instance;
  static String get _uid => FirebaseAuth.instance.currentUser?.uid ?? '';

  static Future<String?> uploadImage(XFile file) async {
    if (_uid.isEmpty) return null;
    final ref = _storage.ref(
        'portfolio/$_uid/${DateTime.now().millisecondsSinceEpoch}.jpg');
    final bytes = await file.readAsBytes();
    await ref.putData(
        bytes, SettableMetadata(contentType: 'image/jpeg'));
    return await ref.getDownloadURL();
  }

  static Future<void> addToPortfolio(String url) async {
    await _db.collection('users').doc(_uid).set({
      'portfolio': FieldValue.arrayUnion([url]),
    }, SetOptions(merge: true));
  }

  static Future<void> removeFromPortfolio(String url) async {
    // Delete from Storage
    try {
      await _storage.refFromURL(url).delete();
    } catch (_) {}
    // Remove from Firestore
    await _db.collection('users').doc(_uid).set({
      'portfolio': FieldValue.arrayRemove([url]),
    }, SetOptions(merge: true));
  }
}
