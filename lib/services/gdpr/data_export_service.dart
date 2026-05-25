import 'dart:convert';
import 'dart:io';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// GDPR Article 20 — right to data portability.
///
/// Calls the `exportMyData` callable function (europe-west1), writes the
/// returned JSON to a temp file, and opens the OS share sheet so the
/// user can save it locally or email it to themselves.
class DataExportService {
  DataExportService._();
  static final DataExportService instance = DataExportService._();

  Future<File> _writeTempJsonFile(String json) async {
    final dir = await getTemporaryDirectory();
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'anon';
    final ts = DateTime.now().toIso8601String().replaceAll(':', '-');
    final file = File('${dir.path}/repose-data-$uid-$ts.json');
    await file.writeAsString(json, flush: true);
    return file;
  }

  /// Runs the export end-to-end. Throws on failure so the caller can
  /// surface a SnackBar — silent failure here would leave the user
  /// thinking nothing happened.
  Future<void> exportAndShare() async {
    final functions =
        FirebaseFunctions.instanceFor(region: 'europe-west1');
    final result = await functions.httpsCallable('exportMyData').call();

    final payload = result.data;
    final pretty = const JsonEncoder.withIndent('  ').convert(payload);
    final file = await _writeTempJsonFile(pretty);

    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/json')],
      subject: 'RePose — my data export',
    );
  }
}
