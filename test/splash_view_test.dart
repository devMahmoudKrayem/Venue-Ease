import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:venue_ease/controllers/auth_controller.dart';
import 'package:venue_ease/models/user_model.dart';
import 'package:venue_ease/views/admin_dashboard_view.dart';
import 'package:venue_ease/views/customer_home_view.dart';
import 'package:venue_ease/views/login_view.dart';
import 'package:venue_ease/views/splash_view.dart';
import 'package:venue_ease/views/widgets/venue_logo.dart';

import 'helpers/tiny_image_asset_bundle.dart';

class _StubAuthController extends AuthController {
  final UserModel? sessionUser;
  int sessionCalls = 0;

  _StubAuthController({this.sessionUser});

  @override
  Future<UserModel?> checkCurrentSession() async {
    sessionCalls++;
    return sessionUser;
  }
}

void main() {
  testWidgets(
    'SplashView shows brand mark and tagline, checks session, and routes unauthenticated users to LoginView',
    (tester) async {
      tester.view.physicalSize = const Size(600, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final auth = _StubAuthController();

      await tester.pumpWidget(
        DefaultAssetBundle(
          bundle: TinyImageAssetBundle(),
          child: MaterialApp(
            home: SplashView(
              authController: auth,
              initialDelay: const Duration(milliseconds: 200),
              minLoadingDuration: const Duration(milliseconds: 200),
            ),
          ),
        ),
      );

      // Phase 1: Initial brand state
      expect(find.byType(VenueLogoMark), findsOneWidget);
      expect(find.text('VenueEase'), findsOneWidget);
      expect(find.text('Halls, rooms and event venues'), findsOneWidget);
      expect(find.text('Checking your session'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      // Phase 2: Checking session
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Checking your session'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(auth.sessionCalls, 1);

      // Complete minimum loading duration and fade transition
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      expect(find.byType(LoginView), findsOneWidget);
      expect(find.byType(SplashView), findsNothing);
    },
  );

  testWidgets('SplashView routes authenticated customer to CustomerHomeView', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final auth = _StubAuthController(
      sessionUser: UserModel(
        uid: 'c1',
        firstName: 'Hamza',
        lastName: 'Barakat',
        email: 'hamza@venueease.com',
        role: 'customer',
      ),
    );

    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: TinyImageAssetBundle(),
        child: MaterialApp(
          home: SplashView(
            authController: auth,
            initialDelay: const Duration(milliseconds: 50),
            minLoadingDuration: const Duration(milliseconds: 50),
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pumpAndSettle();

    expect(find.byType(CustomerHomeView), findsOneWidget);
    expect(find.text('Customer Home'), findsOneWidget);
  });

  testWidgets('SplashView routes authenticated admin to AdminDashboardView', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final auth = _StubAuthController(
      sessionUser: UserModel(
        uid: 'a1',
        firstName: 'Noor',
        lastName: 'Admin',
        email: 'admin@venueease.com',
        role: 'admin',
      ),
    );

    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: TinyImageAssetBundle(),
        child: MaterialApp(
          home: SplashView(
            authController: auth,
            initialDelay: const Duration(milliseconds: 50),
            minLoadingDuration: const Duration(milliseconds: 50),
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pumpAndSettle();

    expect(find.byType(AdminDashboardView), findsOneWidget);
    expect(find.text('Admin Dashboard'), findsOneWidget);
  });
}
