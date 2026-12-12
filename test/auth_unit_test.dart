import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:venue_ease/controllers/auth_controller.dart';
import 'package:venue_ease/models/auth_failure.dart';
import 'package:venue_ease/models/user_model.dart';
import 'package:venue_ease/services/cloudinary_service.dart';

class _FakeUser implements User {
  @override
  final String uid;
  String? updatedDisplayName;
  String? updatedPhotoUrl;

  _FakeUser(this.uid);

  @override
  Future<void> updateDisplayName(String? displayName) async {
    updatedDisplayName = displayName;
  }

  @override
  Future<void> updatePhotoURL(String? photoURL) async {
    updatedPhotoUrl = photoURL;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeUserCredential implements UserCredential {
  @override
  final User user;
  _FakeUserCredential(this.user);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeFirebaseAuth implements FirebaseAuth {
  final _FakeUser? fakeUser;
  final FirebaseAuthException? signInError;
  int signOutCalls = 0;

  _FakeFirebaseAuth(this.fakeUser, {this.signInError});

  @override
  User? get currentUser => fakeUser;

  @override
  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    return _FakeUserCredential(fakeUser!);
  }

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    if (signInError != null) throw signInError!;
    return _FakeUserCredential(fakeUser!);
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _FakeDocumentSnapshot implements DocumentSnapshot<Map<String, dynamic>> {
  final Map<String, dynamic>? _data;
  _FakeDocumentSnapshot(this._data);

  @override
  bool get exists => _data != null;

  @override
  Map<String, dynamic>? data() => _data;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _FakeDocumentReference
    implements DocumentReference<Map<String, dynamic>> {
  final Map<String, Map<String, dynamic>> store;
  final String docId;
  _FakeDocumentReference(this.store, this.docId);

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) async {
    store[docId] = Map<String, dynamic>.from(data);
  }

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([
    GetOptions? options,
  ]) async {
    return _FakeDocumentSnapshot(store[docId]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _FakeCollectionReference
    implements CollectionReference<Map<String, dynamic>> {
  final Map<String, Map<String, dynamic>> store;
  _FakeCollectionReference(this.store);

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) {
    return _FakeDocumentReference(store, path ?? '');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeFirestore implements FirebaseFirestore {
  final Map<String, Map<String, dynamic>> users = {};

  @override
  CollectionReference<Map<String, dynamic>> collection(String collectionPath) {
    expect(collectionPath, 'users');
    return _FakeCollectionReference(users);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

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

  group('AuthController Registration & Photo Persistence', () {
    test('awaits Cloudinary upload and persists secure_url to Firestore and Auth', () async {
      const expectedUrl =
          'https://res.cloudinary.com/dkirz5ucj/image/upload/v170000/avatar.jpg';
      final fakeUser = _FakeUser('uid_42');
      final fakeAuth = _FakeFirebaseAuth(fakeUser);
      final fakeFirestore = _FakeFirestore();
      final cloudinary = CloudinaryService(
        client: MockClient.streaming((request, body) async {
          return http.StreamedResponse(
            Stream.value(utf8.encode('{"secure_url":"$expectedUrl"}')),
            200,
          );
        }),
      );

      final controller = AuthController(
        auth: fakeAuth,
        firestore: fakeFirestore,
        cloudinary: cloudinary,
      );

      final result = await controller.registerCustomer(
        firstName: 'Hamza',
        lastName: 'Barakat',
        email: 'hamza@venueease.com',
        password: 'password123',
        profileImageBytes: Uint8List.fromList([1, 2, 3, 4]),
        profileImageFilename: 'avatar.jpg',
      );

      expect(result.photoUploadError, isNull);
      expect(result.user.photoUrl, expectedUrl);
      expect(fakeFirestore.users['uid_42']?['photoUrl'], expectedUrl);
      expect(fakeFirestore.users['uid_42']?['role'], 'customer');
      expect(fakeUser.updatedDisplayName, 'Hamza Barakat');
      expect(fakeUser.updatedPhotoUrl, expectedUrl);
    });
  });

  group('AuthController.checkCurrentSession', () {
    test('returns null safely when Firebase is not initialized', () async {
      final controller = AuthController();
      expect(await controller.checkCurrentSession(), isNull);
    });

    test('returns null when no user is signed in', () async {
      final controller = AuthController(
        auth: _FakeFirebaseAuth(null),
        firestore: _FakeFirestore(),
      );
      expect(await controller.checkCurrentSession(), isNull);
    });

    test('returns UserModel when signed-in user profile exists', () async {
      final firestore = _FakeFirestore();
      firestore.users['uid_99'] = {
        'uid': 'uid_99',
        'firstName': 'Sara',
        'lastName': 'Ali',
        'email': 'sara@venueease.com',
        'role': 'customer',
        'photoUrl': 'https://res.cloudinary.com/demo/image/upload/sara.jpg',
      };
      final controller = AuthController(
        auth: _FakeFirebaseAuth(_FakeUser('uid_99')),
        firestore: firestore,
      );

      final user = await controller.checkCurrentSession();
      expect(user, isNotNull);
      expect(user!.uid, 'uid_99');
      expect(user.fullName, 'Sara Ali');
      expect(user.role, 'customer');
      expect(
        user.photoUrl,
        'https://res.cloudinary.com/demo/image/upload/sara.jpg',
      );
    });
  });

  group('AuthController Login Validation, Sign In & Sign Out', () {
    test(
      'validateLoginEmail and validateLoginPassword return expected errors',
      () {
        expect(
          authController.validateLoginEmail(null),
          'This field is required',
        );
        expect(authController.validateLoginEmail(''), 'This field is required');
        expect(
          authController.validateLoginEmail('bad-email'),
          'Enter a valid email address',
        );
        expect(authController.validateLoginEmail('user@venueease.com'), isNull);

        expect(
          authController.validateLoginPassword(null),
          'This field is required',
        );
        expect(
          authController.validateLoginPassword(''),
          'This field is required',
        );
        expect(authController.validateLoginPassword('secret'), isNull);
      },
    );

    test('signIn returns customer UserModel from Firestore', () async {
      final firestore = _FakeFirestore();
      firestore.users['cust_1'] = {
        'uid': 'cust_1',
        'firstName': 'Lina',
        'lastName': 'Haddad',
        'email': 'lina@venueease.com',
        'role': 'customer',
      };
      final controller = AuthController(
        auth: _FakeFirebaseAuth(_FakeUser('cust_1')),
        firestore: firestore,
      );

      final user = await controller.signIn(
        email: 'lina@venueease.com',
        password: 'password123',
      );
      expect(user.uid, 'cust_1');
      expect(user.role, 'customer');
      expect(user.fullName, 'Lina Haddad');
    });

    test('signIn returns admin UserModel from Firestore', () async {
      final firestore = _FakeFirestore();
      firestore.users['adm_1'] = {
        'uid': 'adm_1',
        'firstName': 'Omar',
        'lastName': 'Admin',
        'email': 'admin@venueease.com',
        'role': 'admin',
      };
      final controller = AuthController(
        auth: _FakeFirebaseAuth(_FakeUser('adm_1')),
        firestore: firestore,
      );

      final user = await controller.signIn(
        email: 'admin@venueease.com',
        password: 'password123',
      );
      expect(user.uid, 'adm_1');
      expect(user.role, 'admin');
    });

    test(
      'signIn maps wrong-password and invalid-credential to AuthFailure',
      () async {
        for (final code in ['wrong-password', 'invalid-credential']) {
          final controller = AuthController(
            auth: _FakeFirebaseAuth(
              null,
              signInError: FirebaseAuthException(code: code),
            ),
            firestore: _FakeFirestore(),
          );

          await expectLater(
            controller.signIn(email: 'a@b.com', password: 'wrong'),
            throwsA(
              isA<AuthFailure>()
                  .having(
                    (e) => e.isInvalidCredentials,
                    'isInvalidCredentials',
                    isTrue,
                  )
                  .having(
                    (e) => e.message,
                    'message',
                    'Incorrect email or password',
                  ),
            ),
          );
        }
      },
    );

    test('signIn maps network-request-failed to network AuthFailure', () async {
      final controller = AuthController(
        auth: _FakeFirebaseAuth(
          null,
          signInError: FirebaseAuthException(code: 'network-request-failed'),
        ),
        firestore: _FakeFirestore(),
      );

      await expectLater(
        controller.signIn(email: 'a@b.com', password: 'password123'),
        throwsA(
          isA<AuthFailure>().having(
            (e) => e.isNetworkError,
            'isNetworkError',
            isTrue,
          ),
        ),
      );
    });

    test('signOut delegates to FirebaseAuth.signOut', () async {
      final fakeAuth = _FakeFirebaseAuth(_FakeUser('u1'));
      final controller = AuthController(
        auth: fakeAuth,
        firestore: _FakeFirestore(),
      );

      await controller.signOut();
      expect(fakeAuth.signOutCalls, 1);
    });
  });
}
