import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

Color presenceColor(Map<String, dynamic>? userData) {
  final p = userData?['presence'];

  String state = 'offline';
  dynamic ts;

  if (p is Map) {
    state = (p['state'] ?? 'offline').toString();
    ts = p['lastActiveAt'];
  } else if (p is String) {
    state = p; // π.χ. "online"
    ts = userData?['lastActiveAt']; // fallback
  } else {
    state = (userData?['presenceState'] ?? 'offline').toString();
    ts = userData?['lastActiveAt'];
  }

  DateTime? last;
  if (ts is Timestamp) last = ts.toDate();

  if (last == null) return Colors.red;

  final diff = DateTime.now().difference(last);
  if (diff.inMinutes >= 10) return Colors.red;

  if (state == 'online') return Colors.green;
  if (state == 'idle') return Colors.yellow;
  return Colors.red;
}
