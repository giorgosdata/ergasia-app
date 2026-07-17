import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:ergasiagr/main.dart'; // global presence
import 'package:ergasiagr/services/locale/locale_controller.dart';

class AuthRepo {
  String _normKey(String v) =>
      v.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  Future<String?> fetchMyLocaleCode() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    final snap = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    if (!snap.exists) return null;
    final data = snap.data() ?? {};
    final prefs = (data['prefs'] is Map)
        ? Map<String, dynamic>.from(data['prefs'] as Map)
        : <String, dynamic>{};
    final v = prefs['locale'];
    if (v is String && v.trim().isNotEmpty) return v.trim();
    return null;
  }

  Future<void> applyLocaleFromAccount(BuildContext context) async {
    final code = await fetchMyLocaleCode();
    if (code == null || code.isEmpty) return;
    if (!context.mounted) return;
    await context.read<LocaleController>().setLocale(Locale(code));
  }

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
    required Map<String, dynamic> consent,
  }) async {
    final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = cred.user!.uid;

    await FirebaseFirestore.instance.collection('users').doc(uid).set({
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
      'consent': {
        ...consent,
        'acceptedAt': FieldValue.serverTimestamp(),
      },
      'presence': {'state': 'online'},
      'prefs': {'locale': localeCode},
      'rating': 3.0,
      'skills': [],
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    try {
      await presence.onAuthSignedIn();
    } catch (_) {}
  }

  Future<void> signIn(String email, String password) async {
    await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = FirebaseAuth.instance.currentUser!.uid;
    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      'presence': {'state': 'online'},
    }, SetOptions(merge: true));
    await presence.onAuthSignedIn();
  }

  Future<void> signInWithGoogle({required String localeCode}) async {
    throw Exception('Google sign-in is not available in this build.');
  }

  Future<void> signInWithApple({required String localeCode}) async {
    throw Exception('Apple sign-in is not available in this build.');
  }

  Future<void> signInAnonymously() async {
    await FirebaseAuth.instance.signInAnonymously();
  }

  String? primaryProviderId() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    if (user.isAnonymous) return null;
    return user.providerData.isNotEmpty ? user.providerData.first.providerId : 'password';
  }

  Future<void> reauthenticateWithPassword(String password) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final cred = EmailAuthProvider.credential(email: user.email!, password: password);
    await user.reauthenticateWithCredential(cred);
  }

  Future<bool> reauthenticateWithGoogle() async => false;

  Future<void> reauthenticateWithApple() async {}

  Future<void> signOut() async {
    await presence.onAuthSignedOut();
    await FirebaseAuth.instance.signOut();
  }
}
