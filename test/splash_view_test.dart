import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:venue_ease/controllers/auth_controller.dart';
import 'package:venue_ease/models/user_model.dart';
import 'package:venue_ease/views/register_view.dart';
import 'package:venue_ease/views/splash_view.dart';
import 'package:venue_ease/views/widgets/venue_logo.dart';

class _StubAuthController extends AuthController {
  int sessionCalls = 0;

  @override
  Future<UserModel?> checkCurrentSession() async {
    sessionCalls++;
    return null;
  }
}

void main() {
  testWidgets(
    'SplashView shows brand mark and tagline, transitions to checking session, and navigates to RegisterView',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final auth = _StubAuthController();

      await tester.pumpWidget(
        MaterialApp(
          home: SplashView(
            authController: auth,
            initialDelay: const Duration(milliseconds: 200),
            minLoadingDuration: const Duration(milliseconds: 200),
          ),
        ),
      );

      // Phase 1: Initial brand state
      expect(find.byType(VenueLogoMark), findsOneWidget);
      expect(find.text('VenueEase'), findsOneWidget);
      expect(find.text('Halls, rooms and event venues'), findsOneWidget);
      expect(find.text('Checking your session'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      // Advance into Phase 2: Checking session
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Checking your session'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(auth.sessionCalls, 1);

      // Complete minimum loading duration and fade transition
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      expect(find.byType(RegisterView), findsOneWidget);
      expect(find.byType(SplashView), findsNothing);
    },
  );
}
