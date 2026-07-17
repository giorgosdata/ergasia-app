import 'package:cloud_firestore/cloud_firestore.dart';

// Snapshot types that mirror the shape expected by existing screens.
class LocalDocSnapshot {
  final String id;
  final Map<String, dynamic>? _data;
  bool get exists => _data != null;
  Map<String, dynamic>? data() => _data;
  LocalDocSnapshot(this.id, this._data);
}

class LocalQueryDocSnapshot extends LocalDocSnapshot {
  LocalQueryDocSnapshot(super.id, super.data);
}

class LocalQuerySnapshot {
  final List<LocalQueryDocSnapshot> docs;
  LocalQuerySnapshot(this.docs);
}

// Firestore-backed store — drop-in replacement for the old in-memory store.
class LocalStore {
  LocalStore._();
  static final LocalStore instance = LocalStore._();

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  // ── read ──────────────────────────────────────────────────────────────────

  Future<LocalDocSnapshot> get(String collection, String docId) async {
    final snap = await _db.collection(collection).doc(docId).get();
    return LocalDocSnapshot(snap.id, snap.exists ? snap.data() : null);
  }

  // ── write ─────────────────────────────────────────────────────────────────

  Future<void> set(
    String collection,
    String docId,
    Map<String, dynamic> data, {
    bool merge = false,
  }) async {
    if (!merge) {
      await _db.collection(collection).doc(docId).set(data);
      return;
    }
    // When merging with dot-notation keys, use update() so Firestore expands
    // them as nested-field paths (e.g. 'seen.uid123' → seen: {uid123: …}).
    final hasDots = data.keys.any((k) => k.contains('.'));
    if (hasDots) {
      try {
        await _db.collection(collection).doc(docId).update(data);
      } on FirebaseException catch (e) {
        if (e.code == 'not-found') {
          await _db.collection(collection).doc(docId).set(_expandDotKeys(data));
        } else {
          rethrow;
        }
      }
    } else {
      await _db.collection(collection).doc(docId).set(data, SetOptions(merge: true));
    }
  }

  Future<void> update(
    String collection,
    String docId,
    Map<String, dynamic> data,
  ) async {
    try {
      await _db.collection(collection).doc(docId).update(data);
    } on FirebaseException catch (e) {
      if (e.code == 'not-found') {
        await _db.collection(collection).doc(docId).set(_expandDotKeys(data));
      } else {
        rethrow;
      }
    }
  }

  Future<void> delete(String collection, String docId) async {
    await _db.collection(collection).doc(docId).delete();
  }

  Future<String> add(String collection, Map<String, dynamic> data) async {
    final ref = await _db.collection(collection).add(data);
    return ref.id;
  }

  // ── streams ───────────────────────────────────────────────────────────────

  Stream<LocalDocSnapshot> docStream(String collection, String docId) {
    return _db
        .collection(collection)
        .doc(docId)
        .snapshots()
        .map((snap) => LocalDocSnapshot(snap.id, snap.exists ? snap.data() : null));
  }

  Stream<LocalQuerySnapshot> queryStream(
    String collection, {
    String? whereField,
    dynamic whereValue,
  }) {
    Query<Map<String, dynamic>> q = _db.collection(collection);
    if (whereField != null) {
      q = q.where(whereField, isEqualTo: whereValue);
    }
    return q.snapshots().map(
      (snap) => LocalQuerySnapshot(
        snap.docs.map((d) => LocalQueryDocSnapshot(d.id, d.data())).toList(),
      ),
    );
  }

  // ── one-shot query ────────────────────────────────────────────────────────

  Future<LocalQuerySnapshot> query(
    String collection, {
    String? whereField,
    dynamic whereValue,
  }) async {
    Query<Map<String, dynamic>> q = _db.collection(collection);
    if (whereField != null) {
      q = q.where(whereField, isEqualTo: whereValue);
    }
    final snap = await q.get();
    return LocalQuerySnapshot(
      snap.docs.map((d) => LocalQueryDocSnapshot(d.id, d.data())).toList(),
    );
  }

  // ── helpers ───────────────────────────────────────────────────────────────

  // Converts dot-notation keys to nested maps, used when creating a missing doc.
  Map<String, dynamic> _expandDotKeys(Map<String, dynamic> data) {
    final result = <String, dynamic>{};
    for (final entry in data.entries) {
      if (!entry.key.contains('.')) {
        result[entry.key] = entry.value;
        continue;
      }
      final parts = entry.key.split('.');
      var current = result;
      for (var i = 0; i < parts.length - 1; i++) {
        final child = current.putIfAbsent(parts[i], () => <String, dynamic>{});
        if (child is Map<String, dynamic>) current = child;
      }
      current[parts.last] = entry.value;
    }
    return result;
  }
}
