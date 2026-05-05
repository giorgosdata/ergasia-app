import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:mixalis_app/main.dart'; // global presence
import 'package:provider/provider.dart';

import 'package:mixalis_app/services/locale/locale_controller.dart';

class AuthRepo {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String _normKey(String v) =>
      v.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  // ============================================================
  // ✅ Locale (multi-device): read from Firestore + apply to app
  // ============================================================

  Future<String?> fetchMyLocaleCode() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;

    final snap = await _db.collection('users').doc(uid).get();
    if (!snap.exists) return null;

    final data = snap.data() ?? {};
    final prefs = (data['prefs'] is Map)
        ? Map<String, dynamic>.from(data['prefs'])
        : <String, dynamic>{};

    final v = prefs['locale'];
    if (v is String && v.trim().isNotEmpty) return v.trim();
    return null;
  }

  Future<void> applyLocaleFromAccount(BuildContext context) async {
    final code = await fetchMyLocaleCode(); // "el" / "en"
    if (code == null || code.isEmpty) return;
    if (!context.mounted) return;

    await context.read<LocaleController>().setLocale(Locale(code));
  }

  // -------------------- Register (Email/Pass) --------------------
  Future<void> register(
      String email,
      String password, {
        required String nickname,
        required int? age,
        required String job,
        String jobSpecialty = '',
        required String country,
        required String localeCode,
        required String residence,
        String city = '',
        String gender = '',
        required List<String> languages,
        required Map<String, dynamic> status,
        required String avatar,
        required Map<String, dynamic> work,
      }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = cred.user;
    if (user == null) throw Exception('No user returned');

    // Fire-and-forget verification email. Non-blocking on purpose:
    // a network blip on send shouldn't fail the whole signup.
    try {
      await user.sendEmailVerification();
    } catch (_) {}

    final uid = user.uid;
    final token = await FirebaseMessaging.instance.getToken();

    await _db.collection('users').doc(uid).set({
      'email': email,
      'nickname': nickname,
      'age': age,
      'job': job,
      'jobKey': _normKey(job),
      'jobSpecialty': jobSpecialty,
      'country': country,
      'countryKey': _normKey(country),
      'residence': residence,
      'city': city,
      'gender': gender,
      'languages': languages,
      'status': status,
      'avatar': avatar,
      'work': work,
      'fcmToken': token,
      'presence': {
        'state': 'online',
        'lastActiveAt': FieldValue.serverTimestamp(),
      },
      'prefs': {
        'locale': localeCode,
      },
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await presence.onAuthSignedIn();
  }

  // -------------------- Sign In (Email/Pass) --------------------
  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);

    final uid = _auth.currentUser!.uid;
    final token = await FirebaseMessaging.instance.getToken();

    await _db.collection('users').doc(uid).set({
      'fcmToken': token,
      'presence': {
        'state': 'online',
        'lastActiveAt': FieldValue.serverTimestamp(),
      },
    }, SetOptions(merge: true));

    await presence.onAuthSignedIn();
  }

  // -------------------- Google Sign-In --------------------
  Future<void> signInWithGoogle({required String localeCode}) async {
    final googleUser = await GoogleSignIn().signIn();
    if (googleUser == null) {
      throw FirebaseAuthException(code: 'canceled', message: 'Canceled');
    }

    final googleAuth = await googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final cred = await _auth.signInWithCredential(credential);
    final user = cred.user;
    if (user == null) {
      throw FirebaseAuthException(code: 'no-user', message: 'No user returned');
    }

    final uid = user.uid;
    final token = await FirebaseMessaging.instance.getToken();

    final docRef = _db.collection('users').doc(uid);
    final snap = await docRef.get();

    if (!snap.exists) {
      final email = user.email ?? '';
      final displayName = (user.displayName ?? '').trim();

      await docRef.set({
        'email': email,
        'nickname': displayName.isNotEmpty ? displayName : 'User',
        'age': null,
        'job': '',
        'jobKey': '',
        'country': '',
        'countryKey': '',
        'avatar': user.photoURL ?? '',
        'fcmToken': token,
        'presence': {
          'state': 'online',
          'lastActiveAt': FieldValue.serverTimestamp(),
        },

        // ✅ save language on first create
        'prefs': {'locale': localeCode},

        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } else {
      // ✅ don’t overwrite existing locale (μόνο αν λείπει)
      final data = snap.data() ?? {};
      final prefs = (data['prefs'] is Map)
          ? Map<String, dynamic>.from(data['prefs'])
          : <String, dynamic>{};

      final hasLocale =
          prefs['locale'] is String && (prefs['locale'] as String).isNotEmpty;

      await docRef.set({
        'fcmToken': token,
        'presence': {
          'state': 'online',
          'lastActiveAt': FieldValue.serverTimestamp(),
        },

        if (!hasLocale) 'prefs': {'locale': localeCode},
      }, SetOptions(merge: true));
    }

    await presence.onAuthSignedIn();
  }

  // -------------------- Apple Sign-In --------------------
  Future<void> signInWithApple({required String localeCode}) async {
    final appleCredential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
    );

    final oauthCredential = OAuthProvider('apple.com').credential(
      idToken: appleCredential.identityToken,
      accessToken: appleCredential.authorizationCode,
    );

    final cred = await _auth.signInWithCredential(oauthCredential);
    final user = cred.user;
    if (user == null) {
      throw FirebaseAuthException(code: 'no-user', message: 'No user returned');
    }

    final uid = user.uid;
    final token = await FirebaseMessaging.instance.getToken();
    final docRef = _db.collection('users').doc(uid);
    final snap = await docRef.get();

    if (!snap.exists) {
      final givenName = appleCredential.givenName ?? '';
      final familyName = appleCredential.familyName ?? '';
      final displayName = '$givenName $familyName'.trim();

      await docRef.set({
        'email': user.email ?? '',
        'nickname': displayName.isNotEmpty ? displayName : 'User',
        'age': null,
        'job': '',
        'jobKey': '',
        'country': '',
        'countryKey': '',
        'avatar': '',
        'fcmToken': token,
        'presence': {
          'state': 'online',
          'lastActiveAt': FieldValue.serverTimestamp(),
        },
        'prefs': {'locale': localeCode},
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } else {
      await docRef.set({
        'fcmToken': token,
        'presence': {
          'state': 'online',
          'lastActiveAt': FieldValue.serverTimestamp(),
        },
      }, SetOptions(merge: true));
    }

    await presence.onAuthSignedIn();
  }

  // -------------------- Anonymous (Guest) --------------------
  Future<void> signInAnonymously() async {
    await _auth.signInAnonymously();
  }

  // -------------------- Sign Out --------------------
  Future<void> signOut() async {
    await presence.onAuthSignedOut();

    try {
      await GoogleSignIn().signOut();
    } catch (_) {}

    await _auth.signOut();
  }
}