import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:venue_ease/controllers/auth_controller.dart';
import 'package:venue_ease/models/auth_failure.dart';
import 'package:venue_ease/models/user_model.dart';
import 'package:venue_ease/views/admin_dashboard_view.dart';
import 'package:venue_ease/views/customer_home_view.dart';
import 'package:venue_ease/views/login_view.dart';
import 'package:venue_ease/views/widgets/login_venue_collage.dart';
import 'package:venue_ease/views/widgets/network_error_banner.dart';

import 'helpers/tiny_image_asset_bundle.dart';

class _StubLoginController extends AuthController {
  final Future<UserModel> Function(String email, String password)? onSignIn;
  int signOutCalls = 0;

  _StubLoginController({this.onSignIn});

  @override
  Future<UserModel> signIn({required String email, required String password}) {
    return onSignIn!(email, password);
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
  }
}

Future<void> _pumpLogin(
  WidgetTester tester, {
  AuthController? controller,
}) async {
  configureTestViewport(tester);
  await tester.pumpWidget(
    DefaultAssetBundle(
      bundle: TinyImageAssetBundle.instance,
      child: MaterialApp(home: LoginView(authController: controller)),
    ),
  );
}

void main() {
  testWidgets('State 1: renders default login layout', (tester) async {
    await _pumpLogin(tester);

    expect(find.text('VenueEase'), findsOneWidget);
    expect(find.text('Every event'), findsOneWidget);
    expect(find.text('deserves'), findsOneWidget);
    expect(find.text('the right room.'), findsOneWidget);
    expect(
      find.text(
        'Sign in to browse venues, check open dates and follow your booking requests.',
      ),
      findsOneWidget,
    );
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);

    final collageImages = tester
        .widgetList<Image>(
          find.descendant(
            of: find.byType(LoginVenueCollage),
            matching: find.byType(Image),
          ),
        )
        .map((img) {
          final provider = img.image;
          return provider is ResizeImage
              ? (provider.imageProvider as AssetImage).assetName
              : (provider as AssetImage).assetName;
        })
        .toList();
    expect(collageImages, [
      'assets/images/login_venue_1.jpg',
      'assets/images/login_venue_2.jpg',
      'assets/images/login_venue_3.jpg',
    ]);
  });

  testWidgets('State 2: empty submit shows validation errors on both fields', (
    tester,
  ) async {
    await _pumpLogin(tester);

    await tester.tap(find.text('Sign in'));
    await tester.pump();

    expect(find.text('This field is required'), findsNWidgets(2));
    expect(find.text('Forgot password?'), findsOneWidget);
  });

  testWidgets(
    'State 3: submitting shows disabled inputs and Signing in spinner',
    (tester) async {
      final completer = Completer<UserModel>();
      final controller = _StubLoginController(
        onSignIn: (_, _) => completer.future,
      );
      await _pumpLogin(tester, controller: controller);

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'user@venueease.com');
      await tester.enterText(fields.at(1), 'password123');
      await tester.tap(find.text('Sign in'));
      await tester.pump();

      expect(find.text('Signing in'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(tester.widget<TextField>(fields.at(0)).enabled, isFalse);
      expect(tester.widget<TextField>(fields.at(1)).enabled, isFalse);

      // Complete cleanly so no dangling futures remain.
      completer.complete(
        UserModel(
          uid: 'u1',
          firstName: 'Test',
          lastName: 'User',
          email: 'user@venueease.com',
        ),
      );
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'State 4: wrong credentials shows inline error and clears on edit',
    (tester) async {
      final controller = _StubLoginController(
        onSignIn: (_, _) async => throw const AuthFailure(
          code: 'invalid-credentials',
          message: 'Incorrect email or password',
        ),
      );
      await _pumpLogin(tester, controller: controller);

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'user@venueease.com');
      await tester.enterText(fields.at(1), 'wrongpass');
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      expect(find.text('Incorrect email or password'), findsOneWidget);
      expect(find.text('Forgot password?'), findsOneWidget);

      await tester.enterText(fields.at(1), 'newpass');
      await tester.pump();
      expect(find.text('Incorrect email or password'), findsNothing);
    },
  );

  testWidgets('State 5: network error displays floating No internet banner', (
    tester,
  ) async {
    final controller = _StubLoginController(
      onSignIn: (_, _) async => throw const AuthFailure(
        code: 'network-error',
        message: 'No internet connection',
      ),
    );
    await _pumpLogin(tester, controller: controller);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'user@venueease.com');
    await tester.enterText(fields.at(1), 'password123');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.byType(NetworkErrorBanner), findsOneWidget);
    expect(find.text('No internet connection'), findsOneWidget);
    expect(find.text('Check your connection and try again.'), findsOneWidget);

    await tester.tap(find.byType(NetworkErrorBanner));
    await tester.pump();
    expect(find.byType(NetworkErrorBanner), findsNothing);
  });

  testWidgets(
    'routes user role to CustomerHomeView and Sign out returns to LoginView',
    (tester) async {
      final controller = _StubLoginController(
        onSignIn: (_, _) async => UserModel(
          uid: 'c1',
          firstName: 'Hamza',
          lastName: 'Barakat',
          email: 'hamza@venueease.com',
          role: 'user',
        ),
      );
      await _pumpLogin(tester, controller: controller);

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'hamza@venueease.com');
      await tester.enterText(fields.at(1), 'password123');
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      expect(find.byType(CustomerHomeView), findsOneWidget);
      expect(find.byType(CustomerHomeView), findsOneWidget);
      // No Firebase in unit tests, so venues fail to load (offline view).
      expect(find.text('Could not load venues'), findsOneWidget);

      await tester.tap(find.byTooltip('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Hamza Barakat'), findsOneWidget);
      expect(find.text('user'), findsOneWidget);
      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();

      expect(controller.signOutCalls, 1);
      expect(find.byType(LoginView), findsOneWidget);
    },
  );

  testWidgets(
    'routes admin to AdminDashboardView and Sign out returns to LoginView',
    (tester) async {
      final controller = _StubLoginController(
        onSignIn: (_, _) async => UserModel(
          uid: 'a1',
          firstName: 'Noor',
          lastName: 'Admin',
          email: 'admin@venueease.com',
          role: 'admin',
        ),
      );
      await _pumpLogin(tester, controller: controller);

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'admin@venueease.com');
      await tester.enterText(fields.at(1), 'password123');
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      expect(find.byType(AdminDashboardView), findsOneWidget);
      expect(find.text('Admin Dashboard'), findsOneWidget);
      expect(find.text('Noor Admin'), findsOneWidget);
      expect(find.text('admin'), findsOneWidget);

      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();

      expect(controller.signOutCalls, 1);
      expect(find.byType(LoginView), findsOneWidget);
    },
  );
}
