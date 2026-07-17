import 'dart:async';
import 'package:flutter/material.dart';

/// Looping 1-hour countdown based on [createdAt].
/// Automatically resets every hour.
class JobTimerWidget extends StatefulWidget {
  final DateTime createdAt;
  final TextStyle? style;

  const JobTimerWidget({super.key, required this.createdAt, this.style});

  @override
  State<JobTimerWidget> createState() => _JobTimerWidgetState();
}

class _JobTimerWidgetState extends State<JobTimerWidget> {
  late Timer _ticker;
  late int _remaining;

  @override
  void initState() {
    super.initState();
    _remaining = _calc();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _remaining = _calc());
    });
  }

  int _calc() {
    final elapsed =
        DateTime.now().difference(widget.createdAt).inSeconds;
    return 3600 - (elapsed % 3600);
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = (_remaining ~/ 60).toString().padLeft(2, '0');
    final s = (_remaining % 60).toString().padLeft(2, '0');
    return Text('$m:$s', style: widget.style);
  }
}
