import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../local/local_auth_service.dart';
import '../local/local_store.dart';

/// GDPR Article 20 — right to data portability.
///
/// Exports local user data as JSON and opens the OS share sheet.
class DataExportService {
  DataExportService._();
  static final DataExportService instance = DataExportService._();

  Future<File> _writeTempJsonFile(String json) async {
    final dir = await getTemporaryDirectory();
    final uid = LocalAuthService.instance.currentUser?.uid ?? 'anon';
    final ts = DateTime.now().toIso8601String().replaceAll(':', '-');
    final file = File('${dir.path}/worknow-data-$uid-$ts.json');
    await file.writeAsString(json, flush: true);
    return file;
  }

  Future<void> exportAndShare() async {
    final uid = LocalAuthService.instance.currentUser?.uid;
    Map<String, dynamic> payload = {'uid': uid ?? 'unknown'};

    if (uid != null) {
      final snap = await LocalStore.instance.get('users', uid);
      if (snap.exists) {
        payload = {'uid': uid, 'profile': snap.data()};
      }
    }

    final pretty = const JsonEncoder.withIndent('  ').convert(payload);
    final file = await _writeTempJsonFile(pretty);

    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/json')],
      subject: 'ergasia.gr — my data export',
    );
  }
}
