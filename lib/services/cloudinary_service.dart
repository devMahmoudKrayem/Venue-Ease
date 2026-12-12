import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../config/cloudinary_config.dart';

class CloudinaryUploadException implements Exception {
  final String message;
  const CloudinaryUploadException(this.message);

  @override
  String toString() => 'CloudinaryUploadException: $message';
}

/// Uploads images to Cloudinary using an Unsigned Upload Preset.
///
/// Under Cloudinary Dynamic Folders mode, the unsigned preset controls
/// `asset_folder` and unique `public_id` generation, so only `upload_preset`
/// and `file` are sent in the multipart request.
class CloudinaryService {
  final http.Client _client;
  final String cloudName;
  final String uploadPreset;

  CloudinaryService({
    http.Client? client,
    String? cloudName,
    String? uploadPreset,
  }) : _client = client ?? http.Client(),
       cloudName = cloudName ?? CloudinaryConfig.cloudName,
       uploadPreset = uploadPreset ?? CloudinaryConfig.uploadPreset;

  bool get isConfigured =>
      cloudName.isNotEmpty &&
      cloudName != 'YOUR_CLOUD_NAME' &&
      uploadPreset.isNotEmpty &&
      uploadPreset != 'YOUR_UNSIGNED_UPLOAD_PRESET';

  /// Uploads the image at [imagePath] and returns Cloudinary's HTTPS
  /// `secure_url`.
  Future<String> uploadImage(String imagePath) async {
    final file = File(imagePath);
    if (!file.existsSync()) {
      final msg = 'Image file not found: $imagePath';
      debugPrint('Cloudinary upload error: $msg');
      throw CloudinaryUploadException(msg);
    }
    final bytes = await file.readAsBytes();
    final rawName = imagePath.split(RegExp(r'[\\/]')).last;
    return uploadImageBytes(
      bytes,
      filename: rawName.isEmpty ? 'profile_photo.jpg' : rawName,
    );
  }

  /// Uploads raw image [bytes] and returns Cloudinary's HTTPS `secure_url`.
  Future<String> uploadImageBytes(
    Uint8List bytes, {
    String filename = 'profile_photo.jpg',
  }) async {
    if (!isConfigured) {
      const msg =
          'Cloudinary is not configured. Set CLOUDINARY_CLOUD_NAME and '
          'CLOUDINARY_UPLOAD_PRESET (see lib/config/cloudinary_config.dart).';
      debugPrint('Cloudinary upload skipped: $msg');
      throw const CloudinaryUploadException(msg);
    }

    if (bytes.isEmpty) {
      const msg = 'Selected image file is empty.';
      debugPrint('Cloudinary upload error: $msg');
      throw const CloudinaryUploadException(msg);
    }

    final safeFilename = _normalizeFilename(filename);
    final contentType = _mediaTypeForFilename(safeFilename);

    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
    );
    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = uploadPreset
      ..files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: safeFilename,
          contentType: contentType,
        ),
      );

    debugPrint(
      'Cloudinary upload POST $uri (preset=$uploadPreset, file=$safeFilename, '
      'bytes=${bytes.length}, contentType=${contentType.mimeType})',
    );

    final http.Response response;
    try {
      final streamed = await _client.send(request);
      response = await http.Response.fromStream(streamed);
    } catch (e) {
      debugPrint('Cloudinary request failed ($uri): $e');
      throw CloudinaryUploadException('Network error during upload: $e');
    }

    debugPrint(
      'Cloudinary response (${response.statusCode}) from $uri: '
      '${response.body}',
    );

    Map<String, dynamic>? body;
    try {
      body = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      body = null;
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final error = body?['error'];
      final message = error is Map ? error['message'] : null;
      final text =
          message?.toString() ?? 'Upload failed (HTTP ${response.statusCode})';
      throw CloudinaryUploadException(text);
    }

    final rawUrl = body?['secure_url'];
    final url = rawUrl is String ? rawUrl.trim() : '';
    if (url.isEmpty || !url.startsWith('https://')) {
      throw const CloudinaryUploadException(
        'Cloudinary returned an invalid or missing HTTPS secure_url.',
      );
    }
    return url;
  }

  String _normalizeFilename(String filename) {
    final trimmed = filename.trim().split(RegExp(r'[\\/]')).last;
    if (trimmed.isEmpty) return 'profile_photo.jpg';
    if (!trimmed.contains('.')) return '$trimmed.jpg';
    return trimmed;
  }

  MediaType _mediaTypeForFilename(String filename) {
    final lower = filename.toLowerCase();
    if (lower.endsWith('.png')) return MediaType('image', 'png');
    if (lower.endsWith('.webp')) return MediaType('image', 'webp');
    if (lower.endsWith('.heic') || lower.endsWith('.heif')) {
      return MediaType('image', 'heic');
    }
    return MediaType('image', 'jpeg');
  }
}
