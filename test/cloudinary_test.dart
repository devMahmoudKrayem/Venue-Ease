import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:venue_ease/controllers/auth_controller.dart';
import 'package:venue_ease/services/cloudinary_service.dart';

void main() {
  group('Profile image validation', () {
    final controller = AuthController();

    test('accepts allowed extensions under 5 MB', () {
      for (final name in ['a.jpg', 'a.JPEG', 'a.png', 'a.webp']) {
        expect(controller.validateProfileImage(name, 1024), isNull);
      }
    });

    test('rejects other extensions', () {
      expect(
        controller.validateProfileImage('a.gif', 1024),
        'Please choose a JPG, PNG or WEBP image',
      );
    });

    test('rejects files larger than 5 MB', () {
      expect(
        controller.validateProfileImage(
          'a.jpg',
          AuthController.maxProfileImageBytes + 1,
        ),
        'Image is too large. Maximum size is 5 MB',
      );
      expect(
        controller.validateProfileImage(
          'a.jpg',
          AuthController.maxProfileImageBytes,
        ),
        isNull,
      );
    });
  });

  group('CloudinaryService', () {
    late File file;

    setUp(() {
      file = File('${Directory.systemTemp.path}/venue_ease_test.jpg')
        ..writeAsBytesSync([1, 2, 3]);
    });

    tearDown(() {
      if (file.existsSync()) file.deleteSync();
    });

    test('returns secure_url and posts unsigned preset', () async {
      late http.BaseRequest captured;
      final service = CloudinaryService(
        cloudName: 'demo',
        uploadPreset: 'preset',
        client: MockClient.streaming((request, body) async {
          captured = request;
          return http.StreamedResponse(
            Stream.value(utf8.encode('{"secure_url":"https://x/y.jpg"}')),
            200,
          );
        }),
      );

      final url = await service.uploadImage(file.path, publicId: 'uid1');

      expect(url, 'https://x/y.jpg');
      expect(
        captured.url.toString(),
        'https://api.cloudinary.com/v1_1/demo/image/upload',
      );
      final fields = (captured as http.MultipartRequest).fields;
      expect(fields['upload_preset'], 'preset');
      expect(fields['folder'], 'venue_ease/profile_photos');
      expect(fields['public_id'], 'uid1');
      expect(fields.containsKey('api_secret'), isFalse);
    });

    test('throws with Cloudinary error message on failure', () async {
      final service = CloudinaryService(
        cloudName: 'demo',
        uploadPreset: 'preset',
        client: MockClient.streaming((request, body) async {
          return http.StreamedResponse(
            Stream.value(utf8.encode('{"error":{"message":"Bad preset"}}')),
            400,
          );
        }),
      );

      expect(
        service.uploadImage(file.path),
        throwsA(
          isA<CloudinaryUploadException>().having(
            (e) => e.message,
            'message',
            'Bad preset',
          ),
        ),
      );
    });

    test('throws when not configured', () {
      final service = CloudinaryService();
      expect(
        service.uploadImage(file.path),
        throwsA(isA<CloudinaryUploadException>()),
      );
    });
  });
}
