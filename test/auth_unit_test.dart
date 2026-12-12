import 'package:flutter_test/flutter_test.dart';
import 'package:venue_ease/controllers/auth_controller.dart';
import 'package:venue_ease/models/user_model.dart';

void main() {
  late AuthController authController;

  setUp(() {
    authController = AuthController();
  });

  group('AuthController Validation Tests', () {
    test('validateRequired returns exact message for empty input', () {
      expect(authController.validateRequired(null), 'This field is required');
      expect(authController.validateRequired(''), 'This field is required');
      expect(authController.validateRequired('   '), 'This field is required');
      expect(authController.validateRequired('Hamza'), isNull);
    });

    test('validateEmail handles empty, invalid and valid', () {
      expect(authController.validateEmail(null), 'This field is required');
      expect(authController.validateEmail(''), 'This field is required');
      expect(
        authController.validateEmail('ahmed.com'),
        'Please enter a valid email address',
      );
      expect(
        authController.validateEmail('anas@test'),
        'Please enter a valid email address',
      );
      expect(authController.validateEmail('anas@venueease.com'), isNull);
    });

    test('validatePassword handles empty, short and valid', () {
      expect(authController.validatePassword(null), 'This field is required');
      expect(authController.validatePassword(''), 'This field is required');
      expect(
        authController.validatePassword('12345'),
        'Password must be at least 6 characters',
      );
      expect(authController.validatePassword('123456'), isNull);
    });
  });

  group('UserModel Tests', () {
    test('fullName combines first and last name', () {
      final user = UserModel(
        uid: 'u',
        firstName: 'Hamza',
        lastName: 'Barakat',
        email: 'a@b.com',
      );
      expect(user.fullName, 'Hamza Barakat');
      expect(
        UserModel(
          uid: 'u',
          firstName: 'Hamza',
          lastName: '',
          email: 'a@b.c',
        ).fullName,
        'Hamza',
      );
    });

    test('fromMap parses user data correctly', () {
      final user = UserModel.fromMap({
        'uid': 'user_123',
        'firstName': 'Anas',
        'lastName': 'Alhelou',
        'email': 'anas@venueease.com',
        'role': 'customer',
        'photoUrl': 'https://example.com/a.png',
      });

      expect(user.uid, 'user_123');
      expect(user.firstName, 'Anas');
      expect(user.lastName, 'Alhelou');
      expect(user.fullName, 'Anas Alhelou');
      expect(user.email, 'anas@venueease.com');
      expect(user.role, 'customer');
      expect(user.photoUrl, 'https://example.com/a.png');
    });

    test('fromMap uses default values when fields are missing', () {
      final user = UserModel.fromMap({});

      expect(user.uid, '');
      expect(user.fullName, '');
      expect(user.email, '');
      expect(user.role, 'customer');
      expect(user.photoUrl, isNull);
    });

    test('toMap contains expected fields', () {
      final user = UserModel(
        uid: 'user_123',
        firstName: 'Anas',
        lastName: 'Alhelou',
        email: 'anas@venueease.com',
      );

      final map = user.toMap();

      expect(map['uid'], 'user_123');
      expect(map['firstName'], 'Anas');
      expect(map['lastName'], 'Alhelou');
      expect(map['fullName'], 'Anas Alhelou');
      expect(map['email'], 'anas@venueease.com');
      expect(map['role'], 'customer');
      expect(map['photoUrl'], isNull);
      expect(map.containsKey('createdAt'), isTrue);
    });
  });
}
