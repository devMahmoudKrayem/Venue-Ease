import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:venue_ease/controllers/auth_controller.dart';
import 'package:venue_ease/controllers/permission_controller.dart';
import 'package:venue_ease/models/registration_result.dart';
import 'package:venue_ease/models/user_model.dart';
import 'package:venue_ease/views/register_view.dart';

import 'helpers/tiny_image_asset_bundle.dart';

class _EmailTakenController extends AuthController {
  @override
  Future<RegistrationResult> registerCustomer({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? profileImagePath,
    Uint8List? profileImageBytes,
    String? profileImageFilename,
    String? photoUrl,
  }) async {
    throw FirebaseAuthException(code: 'email-already-in-use');
  }
}

class _RecordingController extends AuthController {
  String? lastProfileImagePath;
  Uint8List? lastProfileImageBytes;
  String? lastProfileImageFilename;
  final String? photoUploadError;

  _RecordingController({this.photoUploadError});

  @override
  Future<RegistrationResult> registerCustomer({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? profileImagePath,
    Uint8List? profileImageBytes,
    String? profileImageFilename,
    String? photoUrl,
  }) async {
    lastProfileImagePath = profileImagePath;
    lastProfileImageBytes = profileImageBytes;
    lastProfileImageFilename = profileImageFilename;
    return RegistrationResult(
      user: UserModel(
        uid: 'uid_1',
        firstName: firstName,
        lastName: lastName,
        email: email,
        photoUrl: photoUploadError == null && profileImagePath != null
            ? 'https://res.cloudinary.com/demo/image/upload/v1/a.jpg'
            : null,
      ),
      photoUploadError: photoUploadError,
    );
  }
}

class _FakeImagePicker extends ImagePicker {
  final XFile? file;
  _FakeImagePicker(this.file);

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    return file;
  }
}

class _FakePermissions implements PermissionController {
  final MediaPermissionResult result;
  int calls = 0;
  int settingsOpened = 0;

  _FakePermissions(this.result);

  @override
  Future<MediaPermissionResult> requestGalleryPermission() async {
    calls++;
    return result;
  }

  @override
  Future<MediaPermissionResult> requestCameraPermission() async {
    calls++;
    return result;
  }

  @override
  Future<bool> openDeviceSettings() async {
    settingsOpened++;
    return true;
  }
}

Future<void> _pump(
  WidgetTester tester, {
  AuthController? controller,
  PermissionController? permissions,
  ImagePicker? imagePicker,
}) async {
  tester.view.physicalSize = const Size(600, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    DefaultAssetBundle(
      bundle: TinyImageAssetBundle(),
      child: MaterialApp(
        home: RegisterView(
          authController: controller,
          permissionController: permissions ?? const PermissionController(),
          imagePicker: imagePicker,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('renders default UI', (tester) async {
    await _pump(tester);

    expect(find.text('VenueEase'), findsOneWidget);
    expect(find.text('8 venues ready to book'), findsOneWidget);
    expect(find.text('Halls, rooms and hotel spaces'), findsOneWidget);
    expect(find.text('Create your account'), findsOneWidget);
    expect(
      find.text('Send booking requests and follow them online.'),
      findsOneWidget,
    );
    expect(find.text('Add profile photo'), findsOneWidget);
    expect(find.text('First name'), findsNWidgets(2)); // label + hint
    expect(find.text('Last name'), findsNWidgets(2));
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('shows inline validation errors on empty submit', (tester) async {
    await _pump(tester);

    await tester.tap(find.text('Create account'));
    await tester.pump();

    expect(find.text('This field is required'), findsNWidgets(4));
  });

  testWidgets('shows invalid email and short password messages', (
    tester,
  ) async {
    await _pump(tester);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Hamza');
    await tester.enterText(fields.at(2), 'ahmed.com');
    await tester.enterText(fields.at(3), '123');
    await tester.tap(find.text('Create account'));
    await tester.pump();

    expect(find.text('This field is required'), findsOneWidget);
    expect(find.text('Please enter a valid email address'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);
  });

  testWidgets('password visibility toggle changes obscureText', (tester) async {
    await _pump(tester);

    bool obscured() => tester
        .widget<EditableText>(
          find.descendant(
            of: find.byType(TextFormField).at(3),
            matching: find.byType(EditableText),
          ),
        )
        .obscureText;

    expect(obscured(), isTrue);
    await tester.tap(find.byIcon(Icons.visibility_off_outlined));
    await tester.pump();
    expect(obscured(), isFalse);
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();
    expect(obscured(), isTrue);
  });

  testWidgets('tapping photo area opens the options sheet', (tester) async {
    await _pump(tester);

    await tester.tap(find.text('Add profile photo'));
    await tester.pumpAndSettle();

    expect(find.text('Profile photo'), findsOneWidget);
    expect(find.text('Take photo'), findsOneWidget);
    expect(find.text('Choose from library'), findsOneWidget);
    expect(find.text('Remove photo'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Profile photo'), findsNothing);
  });

  testWidgets('no permission is requested on screen entry', (tester) async {
    final permissions = _FakePermissions(MediaPermissionResult.granted);
    await _pump(tester, permissions: permissions);
    await tester.tap(find.text('Add profile photo'));
    await tester.pumpAndSettle();
    expect(permissions.calls, 0);
  });

  testWidgets('denied gallery permission shows explanatory snackbar', (
    tester,
  ) async {
    final permissions = _FakePermissions(MediaPermissionResult.denied);
    await _pump(tester, permissions: permissions);

    await tester.tap(find.text('Add profile photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose from library'));
    await tester.pumpAndSettle();

    expect(permissions.calls, 1);
    expect(find.textContaining('Gallery access is needed'), findsOneWidget);
    expect(find.text('Open Settings'), findsNothing);
  });

  testWidgets('permanently denied camera offers Open Settings', (tester) async {
    final permissions = _FakePermissions(
      MediaPermissionResult.permanentlyDenied,
    );
    await _pump(tester, permissions: permissions);

    await tester.tap(find.text('Add profile photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take photo'));
    await tester.pumpAndSettle();

    expect(find.text('Open Settings'), findsOneWidget);
    await tester.tap(find.text('Open Settings'));
    await tester.pump();
    expect(permissions.settingsOpened, 1);
  });

  testWidgets('email-already-in-use shows inline error and clears on edit', (
    tester,
  ) async {
    await _pump(tester, controller: _EmailTakenController());

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Hamza');
    await tester.enterText(fields.at(1), 'Barakat');
    await tester.enterText(fields.at(2), 'hamza.barakat@mail.com');
    await tester.enterText(fields.at(3), 'password1');
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    expect(find.text('This email is already registered'), findsOneWidget);

    await tester.enterText(fields.at(2), 'other@mail.com');
    await tester.pump();
    expect(find.text('This email is already registered'), findsNothing);
  });

  testWidgets('picked photo updates preview, passes path, and surfaces error', (
    tester,
  ) async {
    final validPng = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+ip1sAAAAASUVORK5CYII=',
    );
    final tempFile = File('${Directory.systemTemp.path}/widget_photo_test.png')
      ..writeAsBytesSync(validPng);
    addTearDown(() {
      if (tempFile.existsSync()) tempFile.deleteSync();
    });

    final controller = _RecordingController(
      photoUploadError: 'Upload preset not found',
    );
    final permissions = _FakePermissions(MediaPermissionResult.granted);
    final picker = _FakeImagePicker(
      XFile.fromData(
        validPng,
        name: 'widget_photo_test.png',
        path: tempFile.path,
      ),
    );

    await _pump(
      tester,
      controller: controller,
      permissions: permissions,
      imagePicker: picker,
    );

    await tester.tap(find.text('Add profile photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose from library'));
    await tester.pumpAndSettle();

    expect(find.text('Change photo'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Hamza');
    await tester.enterText(fields.at(1), 'Barakat');
    await tester.enterText(fields.at(2), 'hamza.barakat@mail.com');
    await tester.enterText(fields.at(3), 'password1');
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    expect(controller.lastProfileImagePath, tempFile.path);
    expect(controller.lastProfileImageBytes, validPng);
    expect(controller.lastProfileImageFilename, 'widget_photo_test.png');
    expect(find.textContaining('Upload preset not found'), findsOneWidget);
  });
}
