import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:cloud_firestore/cloud_firestore.dart';

class LocalUser {
  final String uid;
  final String? email;
  final bool isAnonymous;
  final bool emailVerified;
  final List<LocalUserInfo> providerData;

  LocalUser({
    required this.uid,
    this.email,
    this.isAnonymous = false,
    this.emailVerified = true,
    this.providerData = const [],
  });
}

class LocalUserInfo {
  final String providerId;
  LocalUserInfo({required this.providerId});
}

class LocalAuthException implements Exception {
  final String code;
  final String? message;
  LocalAuthException({required this.code, this.message});
  @override
  String toString() => 'LocalAuthException($code): $message';
}

class LocalAuthService {
  LocalAuthService._();
  static final LocalAuthService instance = LocalAuthService._();

  fb.FirebaseAuth get _auth => fb.FirebaseAuth.instance;

  LocalUser? _fromFb(fb.User? u) {
    if (u == null) return null;
    return LocalUser(
      uid: u.uid,
      email: u.email,
      isAnonymous: u.isAnonymous,
      emailVerified: u.emailVerified,
      providerData: u.providerData
          .map((p) => LocalUserInfo(providerId: p.providerId))
          .toList(),
    );
  }

  LocalUser? get currentUser => _fromFb(_auth.currentUser);

  Stream<LocalUser?> authStateChanges() => _auth.authStateChanges().map(_fromFb);

  Future<void> init() async {}

  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> register(String email, String password) async {
    await _auth.createUserWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signInAnonymously() async {
    await _auth.signInAnonymously();
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> delete() async {
    final user = _auth.currentUser;
    if (user == null) return;
    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).delete();
    } catch (_) {}
    await user.delete();
  }

  String? primaryProviderId() {
    final u = _auth.currentUser;
    if (u == null) return null;
    if (u.isAnonymous) return null;
    return u.providerData.isNotEmpty ? u.providerData.first.providerId : 'password';
  }

  Future<void> reauthenticateWithPassword(String password) async {
    final u = _auth.currentUser;
    if (u == null || u.email == null) return;
    final cred = fb.EmailAuthProvider.credential(email: u.email!, password: password);
    await u.reauthenticateWithCredential(cred);
  }

  Future<bool> reauthenticateWithGoogle() async => false;

  Future<void> reauthenticateWithApple() async {}
}
