import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:venue_ease/config/cloudinary_config.dart';
import 'package:venue_ease/controllers/auth_controller.dart';
import 'package:venue_ease/services/cloudinary_service.dart';

void main() {
  group('Profile image validation', () {
    final controller = AuthController();

    test(
      'accepts allowed extensions and extensionless temp paths under 5 MB',
      () {
        for (final name in [
          'a.jpg',
          'a.JPEG',
          'a.png',
          'a.webp',
          'a.HEIC',
          'scaled_image_picker_12345',
        ]) {
          expect(controller.validateProfileImage(name, 1024), isNull);
        }
      },
    );

    test('rejects unsupported extensions', () {
      expect(
        controller.validateProfileImage('a.gif', 1024),
        'Please choose a JPG, PNG or WEBP image',
      );
      expect(
        controller.validateProfileImage('doc.pdf', 1024),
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

    test('CloudinaryConfig defaults are active and configured', () {
      expect(CloudinaryConfig.cloudName, 'dkirz5ucj');
      expect(CloudinaryConfig.uploadPreset, 'venue_ease_unsigned');
      expect(CloudinaryConfig.profilePhotosFolder, 'venue_ease/profile_photos');
      expect(CloudinaryConfig.isConfigured, isTrue);
    });

    test(
      'returns secure_url and posts only upload_preset and image file bytes',
      () async {
        late http.BaseRequest captured;
        final service = CloudinaryService(
          client: MockClient.streaming((request, body) async {
            captured = request;
            return http.StreamedResponse(
              Stream.value(
                utf8.encode(
                  '{"secure_url":"https://res.cloudinary.com/dkirz5ucj/image/upload/v1/y.jpg"}',
                ),
              ),
              200,
            );
          }),
        );

        final url = await service.uploadImage(file.path);

        expect(
          url,
          'https://res.cloudinary.com/dkirz5ucj/image/upload/v1/y.jpg',
        );
        expect(
          captured.url.toString(),
          'https://api.cloudinary.com/v1_1/dkirz5ucj/image/upload',
        );
        final multipart = captured as http.MultipartRequest;
        expect(multipart.fields, {'upload_preset': 'venue_ease_unsigned'});
        expect(multipart.fields.containsKey('folder'), isFalse);
        expect(multipart.fields.containsKey('public_id'), isFalse);
        expect(multipart.fields.containsKey('api_secret'), isFalse);
        expect(multipart.files.single.field, 'file');
        expect(multipart.files.single.filename, 'venue_ease_test.jpg');
        expect(multipart.files.single.contentType.mimeType, 'image/jpeg');
        expect(multipart.files.single.length, 3);
      },
    );

    test(
      'uploadImageBytes normalizes extensionless filename and sets png mime',
      () async {
        late http.MultipartRequest captured;
        final service = CloudinaryService(
          client: MockClient.streaming((request, body) async {
            captured = request as http.MultipartRequest;
            return http.StreamedResponse(
              Stream.value(
                utf8.encode(
                  '{"secure_url":"https://res.cloudinary.com/dkirz5ucj/image/upload/v1/p.png"}',
                ),
              ),
              200,
            );
          }),
        );

        final url = await service.uploadImageBytes(
          Uint8List.fromList([10, 20, 30, 40]),
          filename: 'temp_pick',
        );
        expect(
          url,
          'https://res.cloudinary.com/dkirz5ucj/image/upload/v1/p.png',
        );
        expect(captured.files.single.filename, 'temp_pick.jpg');
        expect(captured.files.single.contentType.mimeType, 'image/jpeg');
      },
    );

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
      final service = CloudinaryService(
        cloudName: 'YOUR_CLOUD_NAME',
        uploadPreset: 'YOUR_UNSIGNED_UPLOAD_PRESET',
      );
      expect(
        service.uploadImage(file.path),
        throwsA(isA<CloudinaryUploadException>()),
      );
    });

    test('throws when image file does not exist', () {
      final service = CloudinaryService(
        cloudName: 'demo',
        uploadPreset: 'preset',
      );
      expect(
        service.uploadImage('${Directory.systemTemp.path}/missing_photo.jpg'),
        throwsA(
          isA<CloudinaryUploadException>().having(
            (e) => e.message,
            'message',
            contains('not found'),
          ),
        ),
      );
    });

    test('throws when image file is empty', () {
      final emptyFile = File(
        '${Directory.systemTemp.path}/venue_ease_empty.jpg',
      )..writeAsBytesSync([]);
      addTearDown(() {
        if (emptyFile.existsSync()) emptyFile.deleteSync();
      });

      final service = CloudinaryService(
        cloudName: 'demo',
        uploadPreset: 'preset',
      );
      expect(
        service.uploadImage(emptyFile.path),
        throwsA(
          isA<CloudinaryUploadException>().having(
            (e) => e.message,
            'message',
            contains('empty'),
          ),
        ),
      );
    });
  });
}
