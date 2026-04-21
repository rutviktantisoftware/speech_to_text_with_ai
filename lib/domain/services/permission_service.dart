// domain/services/permission_service.dart
// Handles microphone permission requests gracefully

import 'package:permission_handler/permission_handler.dart';

enum MicPermissionStatus { granted, denied, permanentlyDenied, restricted }

class PermissionService {
  /// Requests microphone permission and returns status
  Future<MicPermissionStatus> requestMicrophonePermission() async {
    final status = await Permission.microphone.request();

    if (status.isGranted) return MicPermissionStatus.granted;
    if (status.isPermanentlyDenied) {
      return MicPermissionStatus.permanentlyDenied;
    }
    if (status.isRestricted) return MicPermissionStatus.restricted;
    return MicPermissionStatus.denied;
  }

  /// Checks current status without requesting
  Future<MicPermissionStatus> checkMicrophonePermission() async {
    final status = await Permission.microphone.status;

    if (status.isGranted) return MicPermissionStatus.granted;
    if (status.isPermanentlyDenied) {
      return MicPermissionStatus.permanentlyDenied;
    }
    if (status.isRestricted) return MicPermissionStatus.restricted;
    return MicPermissionStatus.denied;
  }

  /// Opens OS app-settings so user can manually enable permission
  Future<void> openSettings() => openAppSettings();
}
