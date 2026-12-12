import 'dart:io';

import 'package:permission_handler/permission_handler.dart';

enum MediaPermissionResult { granted, denied, permanentlyDenied }

/// Requests media permissions strictly on demand. Injectable for tests.
class PermissionController {
  const PermissionController();

  Future<MediaPermissionResult> requestGalleryPermission() async {
    var status = await Permission.photos.request();

    // Android <= 12 has no photos permission; fall back to storage.
    if (Platform.isAndroid &&
        !status.isGranted &&
        !status.isLimited &&
        !status.isPermanentlyDenied) {
      final legacy = await Permission.storage.request();
      if (legacy.isGranted || legacy.isLimited) status = legacy;
    }
    return _map(status);
  }

  Future<MediaPermissionResult> requestCameraPermission() async {
    return _map(await Permission.camera.request());
  }

  Future<bool> openDeviceSettings() => openAppSettings();

  MediaPermissionResult _map(PermissionStatus status) {
    if (status.isGranted || status.isLimited) {
      return MediaPermissionResult.granted;
    }
    if (status.isPermanentlyDenied || status.isRestricted) {
      return MediaPermissionResult.permanentlyDenied;
    }
    return MediaPermissionResult.denied;
  }
}
