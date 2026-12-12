import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/cloudinary_config.dart';

class CloudinaryUploadException implements Exception {
  final String message;
  const CloudinaryUploadException(this.message);

  @override
  String toString() => 'CloudinaryUploadException: $message';
}

/// Uploads images to Cloudinary with an unsigned upload preset.
class CloudinaryService {
  final http.Client _client;
  final String cloudName;
  final String uploadPreset;
  final String folder;

  CloudinaryService({
    http.Client? client,
    String? cloudName,
    String? uploadPreset,
    String? folder,
  }) : _client = client ?? http.Client(),
       cloudName = cloudName ?? CloudinaryConfig.cloudName,
       uploadPreset = uploadPreset ?? CloudinaryConfig.uploadPreset,
       folder = folder ?? CloudinaryConfig.profilePhotosFolder;

  bool get isConfigured =>
      cloudName.isNotEmpty &&
      cloudName != 'YOUR_CLOUD_NAME' &&
      uploadPreset.isNotEmpty &&
      uploadPreset != 'YOUR_UNSIGNED_UPLOAD_PRESET';

  /// Uploads the image at [imagePath] and returns Cloudinary's `secure_url`.
  ///
  /// Only `upload_preset` and `folder` are sent (unsigned uploads reject other
  /// parameters such as `public_id` unless the preset allows them).
  Future<String> uploadImage(String imagePath) async {
    if (!isConfigured) {
      const msg =
          'Cloudinary is not configured. Set CLOUDINARY_CLOUD_NAME and '
          'CLOUDINARY_UPLOAD_PRESET (see lib/config/cloudinary_config.dart).';
      debugPrint('Cloudinary upload skipped: $msg');
      throw const CloudinaryUploadException(msg);
    }

    final file = File(imagePath);
    if (!file.existsSync()) {
      final msg = 'Image file not found: $imagePath';
      debugPrint('Cloudinary upload error: $msg');
      throw CloudinaryUploadException(msg);
    }
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) {
      const msg = 'Selected image file is empty.';
      debugPrint('Cloudinary upload error: $msg');
      throw const CloudinaryUploadException(msg);
    }
    final name = imagePath.split(RegExp(r'[\\/]')).last;

    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
    );
    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = uploadPreset
      ..fields['folder'] = folder
      ..files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: name.isEmpty ? 'profile_photo.jpg' : name,
        ),
      );

    final http.Response response;
    try {
      final streamed = await _client.send(request);
      response = await http.Response.fromStream(streamed);
    } catch (e) {
      debugPrint('Cloudinary request failed: $e');
      throw CloudinaryUploadException('Network error during upload: $e');
    }

    // Parse the body even for error statuses to surface Cloudinary's message.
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
      debugPrint(
        'Cloudinary upload error ${response.statusCode}: ${response.body}',
      );
      throw CloudinaryUploadException(text);
    }

    final url = body?['secure_url'];
    if (url is! String || url.isEmpty) {
      debugPrint('Cloudinary response missing secure_url: ${response.body}');
      throw const CloudinaryUploadException('No image URL returned');
    }
    return url;
  }
}
