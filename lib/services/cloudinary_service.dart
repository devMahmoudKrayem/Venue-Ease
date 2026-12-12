import 'dart:convert';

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

  /// Uploads the file at [filePath] and returns Cloudinary's `secure_url`.
  Future<String> uploadImage(String filePath, {String? publicId}) async {
    if (!isConfigured) {
      throw const CloudinaryUploadException('Cloudinary is not configured');
    }

    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
    );
    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = uploadPreset
      ..fields['folder'] = folder;
    if (publicId != null) request.fields['public_id'] = publicId;
    request.files.add(await http.MultipartFile.fromPath('file', filePath));

    final streamed = await _client.send(request);
    final response = await http.Response.fromStream(streamed);

    Map<String, dynamic>? body;
    try {
      body = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      body = null;
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final error = body?['error'];
      final message = error is Map ? error['message'] : null;
      throw CloudinaryUploadException(
        message?.toString() ?? 'Upload failed (${response.statusCode})',
      );
    }

    final url = body?['secure_url'];
    if (url is! String || url.isEmpty) {
      throw const CloudinaryUploadException('No image URL returned');
    }
    return url;
  }
}
