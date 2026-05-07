import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';

class PresenceService with WidgetsBindingObserver {
  PresenceService({
    this.idleAfter = const Duration(seconds: 45),
    this.throttleWrites = const Duration(seconds: 10),
  });

  final Duration idleAfter;

  // ✅ για να μη γράφεις στο Firestore σε κάθε interaction (καίει reads/writes)
  final Duration throttleWrites;

  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  Timer? _idleTimer;
  bool _started = false;

  DateTime? _lastWriteAt; // throttling

  String? get _uid => _auth.currentUser?.uid;

  // Presence is written to a dedicated `presence/{uid}` collection rather
  // than embedded in `users/{uid}.presence`. The user doc was being churned
  // every ~10s by setOnline/setIdle, which fanned out to every listener
  // that subscribed to it (router root, profile screen, lists, etc.) — at
  // 100k MAU this was the dominant write+read cost. Splitting also unlocks
  // a future migration to RTDB for native onDisconnect support.
  DocumentReference<Map<String, dynamic>> _meRef(String uid) =>
      _db.collection('presence').doc(uid);

  Future<void> start() async {
    if (_started) return;
    _started = true;

    WidgetsBinding.instance.addObserver(this);

    if (_uid != null) {
      await setOnline(force: true);
      _resetIdleTimer();
    }
  }

  Future<void> stop() async {
    if (!_started) return;
    _started = false;

    WidgetsBinding.instance.removeObserver(this);
    _idleTimer?.cancel();
  }

  void userInteraction() {
    // κάθε interaction => online + reset idle timer
    setOnline(); // throttled
    _resetIdleTimer();
  }

  Future<void> onAuthSignedIn() async {
    await setOnline(force: true);
    _resetIdleTimer();
  }

  Future<void> onAuthSignedOut() async {
    await setOffline();
    _idleTimer?.cancel();
  }

  bool _canWriteNow({bool force = false}) {
    if (force) return true;
    final now = DateTime.now();
    if (_lastWriteAt == null) {
      _lastWriteAt = now;
      return true;
    }
    if (now.difference(_lastWriteAt!) >= throttleWrites) {
      _lastWriteAt = now;
      return true;
    }
    return false;
  }

  // Doc shape inside presence/{uid} is FLAT (no nested 'presence' map).
  // Consumers can either read the doc directly or wrap it as
  // `{ 'presence': data }` to keep the existing presenceColor() helper
  // signature happy.

  Future<void> setOnline({bool force = false}) async {
    final uid = _uid;
    if (uid == null) return;
    if (!_canWriteNow(force: force)) return;

    await _meRef(uid).set({
      'state': 'online',
      'lastActiveAt': FieldValue.serverTimestamp(),
      'offlineAt': FieldValue.delete(),
    }, SetOptions(merge: true));
  }

  Future<void> setIdle({bool force = false}) async {
    final uid = _uid;
    if (uid == null) return;
    if (!_canWriteNow(force: force)) return;

    await _meRef(uid).set({
      'state': 'idle',
      'lastActiveAt': FieldValue.serverTimestamp(),
      'offlineAt': FieldValue.delete(),
    }, SetOptions(merge: true));
  }

  Future<void> setOffline() async {
    final uid = _uid;
    if (uid == null) return;

    // ΜΗΝ ενημερώνεις lastActiveAt εδώ — θέλουμε να μείνει η τελευταία
    // "active" στιγμή για το "last seen" UI.
    await _meRef(uid).set({
      'state': 'offline',
      'offlineAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  void _resetIdleTimer() {
    _idleTimer?.cancel();
    _idleTimer = Timer(idleAfter, () {
      setIdle(force: true);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_uid == null) return;

    switch (state) {
      case AppLifecycleState.resumed:
        setOnline(force: true);
        _resetIdleTimer();
        break;

      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        _idleTimer?.cancel();
        // ✅ μικρό delay βοηθάει σε Android transitions (λιγότερα false positives)
        Future.delayed(const Duration(milliseconds: 300), () {
          setOffline();
        });
        break;

      case AppLifecycleState.detached:
        _idleTimer?.cancel();
        setOffline();
        break;
    }
  }
}
