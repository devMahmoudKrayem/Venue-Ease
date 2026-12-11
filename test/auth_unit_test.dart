import 'package:flutter_test/flutter_test.dart';
import 'package:venue_ease/controllers/auth_controller.dart';
import 'package:venue_ease/models/user_model.dart';

void main() {
  late AuthController authController;

  setUp(() {
    authController = AuthController();
  });

  group('AuthController Validation Tests', () {
    test('returns error when full name is empty or whitespace', () {
      expect(authController.validateName(null), 'Full name is required');
      expect(authController.validateName(''), 'Full name is required');
      expect(authController.validateName('   '), 'Full name is required');
    });

    test('returns null when full name is valid', () {
      expect(authController.validateName('Anas Alhelou'), isNull);
    });

    test('returns error when email is empty or invalid', () {
      expect(authController.validateEmail(null), 'Email is required');
      expect(authController.validateEmail(''), 'Email is required');
      expect(
        authController.validateEmail('invalid-email'),
        'Enter a valid email',
      );
      expect(authController.validateEmail('anas@test'), 'Enter a valid email');
    });

    test('returns null when email is valid', () {
      expect(authController.validateEmail('anas@venueease.com'), isNull);
    });

    test(
      'returns error when password is empty or shorter than 6 characters',
      () {
        expect(authController.validatePassword(null), 'Password is required');
        expect(authController.validatePassword(''), 'Password is required');
        expect(
          authController.validatePassword('12345'),
          'Password must be at least 6 characters',
        );
      },
    );

    test('returns null when password is 6 characters or more', () {
      expect(authController.validatePassword('123456'), isNull);
    });
  });

  group('UserModel Tests', () {
    test('fromMap parses user data correctly', () {
      final user = UserModel.fromMap({
        'uid': 'user_123',
        'fullName': 'Anas',
        'email': 'anas@venueease.com',
        'role': 'customer',
      });

      expect(user.uid, 'user_123');
      expect(user.fullName, 'Anas');
      expect(user.email, 'anas@venueease.com');
      expect(user.role, 'customer');
    });

    test('fromMap uses default values when fields are missing', () {
      final user = UserModel.fromMap({});

      expect(user.uid, '');
      expect(user.fullName, '');
      expect(user.email, '');
      expect(user.role, 'customer');
    });

    test('toMap contains expected fields', () {
      final user = UserModel(
        uid: 'user_123',
        fullName: 'Anas',
        email: 'anas@venueease.com',
      );

      final map = user.toMap();

      expect(map['uid'], 'user_123');
      expect(map['fullName'], 'Anas');
      expect(map['email'], 'anas@venueease.com');
      expect(map['role'], 'customer');
      expect(map.containsKey('createdAt'), isTrue);
    });
  });
}
