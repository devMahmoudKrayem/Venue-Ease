import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:venue_ease/controllers/auth_controller.dart';
import 'package:venue_ease/controllers/venue_controller.dart';
import 'package:venue_ease/models/user_model.dart';
import 'package:venue_ease/models/venue_failure.dart';
import 'package:venue_ease/models/venue_model.dart';
import 'package:venue_ease/views/customer_home_view.dart';
import 'package:venue_ease/views/login_view.dart';
import 'package:venue_ease/views/widgets/venue_card.dart';

import 'helpers/tiny_image_asset_bundle.dart';

class _StubAuthController extends AuthController {
  int signOutCalls = 0;

  @override
  Future<void> signOut() async {
    signOutCalls++;
  }
}

UserModel _testCustomer() => UserModel(
  uid: 'cust_1',
  firstName: 'Hamza',
  lastName: 'Barakat',
  email: 'hamza@venueease.com',
  role: 'user',
);

Future<void> _pumpHome(
  WidgetTester tester, {
  AuthController? authController,
  VenueController? venueController,
}) async {
  configureTestViewport(tester);
  await tester.pumpWidget(
    DefaultAssetBundle(
      bundle: TinyImageAssetBundle.instance,
      child: MaterialApp(
        home: CustomerHomeView(
          user: _testCustomer(),
          authController: authController ?? _StubAuthController(),
          venueController: venueController,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('shows loading indicator while venues are being fetched', (
    tester,
  ) async {
    final completer = Completer<List<VenueModel>>();
    final controller = VenueController(fetcher: () => completer.future);

    await _pumpHome(tester, venueController: controller);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Hamza Barakat'), findsOneWidget);
    expect(find.text('user'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);

    completer.complete(const []);
    await tester.pumpAndSettle();
  });

  testWidgets(
    'AC-1: displays venue photo, name, capacity, location and safe photo fallback',
    (tester) async {
      final controller = VenueController(
        fetcher: () async => [
          VenueModel(
            id: 'v1',
            name: 'Crystal Ballroom',
            location: 'Downtown Boulevard',
            capacity: 350,
            photoUrl: 'https://cdn.example.com/ballroom.png',
            updatedAt: DateTime.utc(2026, 4, 2),
          ),
          VenueModel(
            id: 'v2',
            name: 'Garden Pavilion',
            location: 'North Terrace',
            capacity: 120,
            photoUrl: 'https://cdn.example.com/broken.png',
            updatedAt: DateTime.utc(2026, 4, 1),
          ),
          VenueModel(
            id: 'v3',
            name: 'Executive Suite',
            location: 'Floor 8',
            capacity: 30,
            photoUrl: '',
            updatedAt: DateTime.utc(2026, 3, 30),
          ),
        ],
      );

      await _pumpHome(tester, venueController: controller);
      await tester.pumpAndSettle();

      expect(find.byType(VenueCard), findsNWidgets(3));
      expect(find.text('Crystal Ballroom'), findsOneWidget);
      expect(find.text('Downtown Boulevard'), findsOneWidget);
      expect(find.text('350 guests'), findsOneWidget);

      expect(find.text('Garden Pavilion'), findsOneWidget);
      expect(find.text('North Terrace'), findsOneWidget);
      expect(find.text('120 guests'), findsOneWidget);

      expect(find.text('Executive Suite'), findsOneWidget);
      expect(find.text('Floor 8'), findsOneWidget);
      expect(find.text('30 guests'), findsOneWidget);

      // Non-empty photoUrls create Image.network widgets with the expected URLs,
      // while failed loads (default test HTTP 400) and empty photoUrls fall back
      // gracefully to the placeholder icon without crashing.
      final images = tester.widgetList<Image>(find.byType(Image)).toList();
      expect(images, hasLength(2));
      expect(
        (images[0].image as NetworkImage).url,
        'https://cdn.example.com/ballroom.png',
      );
      expect(
        (images[1].image as NetworkImage).url,
        'https://cdn.example.com/broken.png',
      );
      expect(find.byIcon(Icons.apartment_rounded), findsNWidgets(3));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('AC-3: shows exact empty message when no venues exist', (
    tester,
  ) async {
    final controller = VenueController(fetcher: () async => const []);

    await _pumpHome(tester, venueController: controller);
    await tester.pumpAndSettle();

    expect(find.text('No venues are available yet'), findsOneWidget);
    expect(find.byType(RefreshIndicator), findsOneWidget);
  });

  testWidgets(
    'AC-2: pull-to-refresh fetches and displays updated venue details',
    (tester) async {
      var fetches = 0;
      final controller = VenueController(
        fetcher: () async {
          fetches++;
          if (fetches == 1) {
            return const [
              VenueModel(
                id: 'v1',
                name: 'Royal Hall',
                location: 'Old City',
                capacity: 200,
              ),
            ];
          }
          return const [
            VenueModel(
              id: 'v1',
              name: 'Royal Hall Grand',
              location: 'New District',
              capacity: 280,
            ),
          ];
        },
      );

      await _pumpHome(tester, venueController: controller);
      await tester.pumpAndSettle();

      expect(find.text('Royal Hall'), findsOneWidget);
      expect(find.text('Old City'), findsOneWidget);
      expect(find.text('200 guests'), findsOneWidget);

      await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
      await tester.pumpAndSettle();

      expect(fetches, 2);
      expect(find.text('Royal Hall Grand'), findsOneWidget);
      expect(find.text('New District'), findsOneWidget);
      expect(find.text('280 guests'), findsOneWidget);
    },
  );

  testWidgets(
    'AC-4: shows exact offline error message and Retry recovers cleanly',
    (tester) async {
      var attempt = 0;
      final controller = VenueController(
        fetcher: () async {
          attempt++;
          if (attempt == 1) {
            throw const VenueFailure.network();
          }
          return const [
            VenueModel(
              id: 'v1',
              name: 'Skyline Lounge',
              location: 'Tower B',
              capacity: 90,
            ),
          ];
        },
      );

      await _pumpHome(tester, venueController: controller);
      await tester.pumpAndSettle();

      expect(
        find.text('Could not load venues. Check your connection and try again'),
        findsOneWidget,
      );
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(attempt, 2);
      expect(find.text('Skyline Lounge'), findsOneWidget);
      expect(find.text('Tower B'), findsOneWidget);
      expect(find.text('90 guests'), findsOneWidget);
    },
  );

  testWidgets('Sign out button signs out and navigates to LoginView', (
    tester,
  ) async {
    final auth = _StubAuthController();
    final controller = VenueController(fetcher: () async => const []);

    await _pumpHome(tester, authController: auth, venueController: controller);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(auth.signOutCalls, 1);
    expect(find.byType(LoginView), findsOneWidget);
  });

  testWidgets('VenueCard invokes optional onTap callback', (tester) async {
    configureTestViewport(tester);
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: VenueCard(
            venue: const VenueModel(
              id: 'v_tap',
              name: 'Tap Hall',
              location: 'Center',
              capacity: 50,
            ),
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    await tester.tap(find.byType(VenueCard));
    expect(tapped, isTrue);
  });
}
