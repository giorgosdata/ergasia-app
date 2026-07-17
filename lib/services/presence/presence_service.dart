import 'dart:async';
import 'package:flutter/widgets.dart';

class PresenceService with WidgetsBindingObserver {
  PresenceService({
    this.idleAfter = const Duration(seconds: 45),
    this.throttleWrites = const Duration(seconds: 10),
  });

  final Duration idleAfter;
  final Duration throttleWrites;

  Timer? _idleTimer;
  bool _started = false;

  Future<void> start() async {
    if (_started) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
  }

  Future<void> stop() async {
    if (!_started) return;
    _started = false;
    WidgetsBinding.instance.removeObserver(this);
    _idleTimer?.cancel();
  }

  void userInteraction() {}

  Future<void> onAuthSignedIn() async {}

  Future<void> onAuthSignedOut() async {}

  Future<void> setOnline({bool force = false}) async {}

  Future<void> setIdle({bool force = false}) async {}

  Future<void> setOffline() async {}

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {}
}
