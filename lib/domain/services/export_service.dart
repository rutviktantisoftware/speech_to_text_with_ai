// domain/services/export_service.dart
// Handles exporting recognized text to a .txt file and sharing

import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_constants.dart';

class ExportService {
  /// Exports [text] as a .txt file and triggers the OS share sheet.
  /// Returns the file path on success, null on failure.
  Future<String?> exportAsText(String text) async {
    try {
      final directory = await getTemporaryDirectory();
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final fileName =
          '${AppConstants.exportFilePrefix}$timestamp${AppConstants.exportFileExt}';
      final filePath = '${directory.path}/$fileName';

      final file = File(filePath);
      await file.writeAsString(text);

      return filePath;
    } catch (e) {
      return null;
    }
  }

  /// Exports and immediately shares the file
  Future<void> shareAsFile(String text) async {
    final path = await exportAsText(text);
    if (path != null) {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(path)],
          subject: 'VoiceScribe – Recognized Speech',
        ),
      );
    }
  }

  /// Shares plain text via the system share sheet
  Future<void> shareText(String text) async {
    await SharePlus.instance.share(
      ShareParams(text: text, subject: 'VoiceScribe – Recognized Speech'),
    );
  }
}
