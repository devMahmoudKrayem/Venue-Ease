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
import 'package:venue_ease/views/venue_details_view.dart';
import 'package:venue_ease/views/widgets/venue_card.dart';
import 'package:venue_ease/views/widgets/venues_loading_skeleton.dart';
import 'package:venue_ease/views/widgets/venues_offline_view.dart';

import 'helpers/tiny_image_asset_bundle.dart';

class _RawThrowingVenueController extends VenueController {
  int attempts = 0;

  @override
  Future<List<VenueModel>> fetchVenues() async {
    attempts++;
    if (attempts == 1) {
      throw StateError('raw controller error');
    }
    return const [
      VenueModel(
        id: 'v1',
        name: 'Recovered Hall',
        location: 'Central',
        capacity: 120,
      ),
    ];
  }
}

class _StubAuthController extends AuthController {
  int signOutCalls = 0;

  @override
  Future<void> signOut() async {
    signOutCalls++;
  }
}

UserModel _testCustomer({String? photoUrl}) => UserModel(
  uid: 'cust_1',
  firstName: 'Hamza',
  lastName: 'Barakat',
  email: 'hamza@venueease.com',
  role: 'user',
  photoUrl: photoUrl,
);

Future<void> _pumpHome(
  WidgetTester tester, {
  AuthController? authController,
  VenueController? venueController,
  UserModel? user,
  DateTime Function()? clock,
}) async {
  configureTestViewport(tester);
  await tester.pumpWidget(
    DefaultAssetBundle(
      bundle: TinyImageAssetBundle.instance,
      child: MaterialApp(
        home: CustomerHomeView(
          user: user ?? _testCustomer(),
          authController: authController ?? _StubAuthController(),
          venueController: venueController,
          clock: clock,
        ),
      ),
    ),
  );
}

VenueController _controllerOf(List<VenueModel> venues) =>
    VenueController(fetcher: () async => venues);

void main() {
  testWidgets('loading state shows skeleton with header, headline and nav', (
    tester,
  ) async {
    final completer = Completer<List<VenueModel>>();
    await _pumpHome(
      tester,
      venueController: VenueController(fetcher: () => completer.future),
    );
    // The skeleton pulses forever, so use pump() rather than pumpAndSettle().
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(VenuesLoadingSkeleton), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Hamza Barakat'), findsOneWidget);
    expect(find.text('Find a venue for'), findsOneWidget);
    expect(find.text('your next '), findsOneWidget);
    expect(find.text(' event.'), findsOneWidget);
    expect(find.text('Venues'), findsOneWidget);
    expect(find.byTooltip('Profile'), findsOneWidget);
    expect(find.byType(VenueHeroCard), findsNothing);

    completer.complete(const []);
    await tester.pumpAndSettle();
    expect(find.byType(VenuesLoadingSkeleton), findsNothing);
  });

  testWidgets('greeting follows the time of day', (tester) async {
    for (final entry in {
      DateTime(2026, 12, 17, 8): 'Good morning',
      DateTime(2026, 12, 17, 14): 'Good afternoon',
      DateTime(2026, 12, 17, 20): 'Good evening',
    }.entries) {
      await _pumpHome(
        tester,
        venueController: _controllerOf(const []),
        clock: () => entry.key,
      );
      await tester.pumpAndSettle();
      expect(find.text(entry.value), findsOneWidget);
    }
  });

  testWidgets('header falls back safely for missing and broken avatar', (
    tester,
  ) async {
    await _pumpHome(
      tester,
      venueController: _controllerOf(const []),
      user: _testCustomer(photoUrl: 'https://cdn.example.com/avatar.png'),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.person_outline), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('bell shows a notifications placeholder snackbar', (
    tester,
  ) async {
    await _pumpHome(tester, venueController: _controllerOf(const []));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Notifications'));
    await tester.pump();
    expect(find.text('Notifications coming soon'), findsOneWidget);

    // The notice must sit above the floating nav bar, not behind it.
    await tester.pump(const Duration(milliseconds: 400));
    final noticeBottom = tester
        .getBottomLeft(find.text('Notifications coming soon'))
        .dy;
    final navTop = tester.getTopLeft(find.byTooltip('Bookings')).dy;
    expect(noticeBottom, lessThan(navTop));
  });

  testWidgets(
    'AC-1: hero + list show photo, name, capacity and location without duplicating the hero',
    (tester) async {
      final venues = [
        VenueModel(
          id: 'v0',
          name: 'No Photo Hall',
          location: 'Zone Z',
          capacity: 30,
          updatedAt: DateTime.utc(2026, 4, 5),
        ),
        VenueModel(
          id: 'v1',
          name: 'Olive Grove Hall',
          location: 'Rimal, Gaza City',
          capacity: 350,
          photoUrl: 'https://cdn.example.com/olive.png',
          updatedAt: DateTime.utc(2026, 4, 4),
        ),
        VenueModel(
          id: 'v2',
          name: 'Grand Ballroom',
          location: 'Marina Hotel, Gaza City',
          capacity: 500,
          photoUrl: 'https://cdn.example.com/broken.png',
          updatedAt: DateTime.utc(2026, 4, 3),
        ),
      ];
      await _pumpHome(tester, venueController: _controllerOf(venues));
      await tester.pumpAndSettle();

      // Hero is the first venue with a photo.
      expect(find.byType(VenueHeroCard), findsOneWidget);
      expect(
        tester.widget<VenueHeroCard>(find.byType(VenueHeroCard)).venue.id,
        'v1',
      );
      expect(find.text('Olive Grove Hall'), findsOneWidget);
      expect(find.text('Rimal, Gaza City'), findsOneWidget);
      expect(find.text('Up to 350 guests'), findsOneWidget);

      // Remaining venues in the list, hero not duplicated.
      expect(find.text('All venues'), findsOneWidget);
      expect(find.text('3 venues'), findsOneWidget);
      expect(find.byType(VenueCard), findsNWidgets(2));
      expect(find.text('No Photo Hall'), findsOneWidget);
      expect(find.text('Up to 30 guests'), findsOneWidget);
      expect(find.text('Grand Ballroom'), findsOneWidget);
      expect(find.text('Marina Hotel, Gaza City'), findsOneWidget);
      expect(find.text('Up to 500 guests'), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right_rounded), findsNWidgets(2));

      // Image.network widgets are created for the hero and photo thumbnail;
      // failed loads and empty URLs fall back to the icon without errors.
      final urls = tester
          .widgetList<Image>(find.byType(Image))
          .map((i) => (i.image as NetworkImage).url)
          .toList();
      expect(urls, [
        'https://cdn.example.com/olive.png',
        'https://cdn.example.com/broken.png',
      ]);
      expect(find.byIcon(Icons.apartment_rounded), findsNWidgets(3));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('hero falls back to the first venue when none has a photo', (
    tester,
  ) async {
    await _pumpHome(
      tester,
      venueController: _controllerOf(const [
        VenueModel(id: 'a', name: 'Alpha', location: 'L1', capacity: 10),
        VenueModel(id: 'b', name: 'Beta', location: 'L2', capacity: 20),
      ]),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<VenueHeroCard>(find.byType(VenueHeroCard)).venue.id,
      'a',
    );
    expect(find.byType(VenueCard), findsOneWidget);
    expect(find.text('2 venues'), findsOneWidget);
  });

  testWidgets('single venue shows "1 venue" and is listed too', (tester) async {
    await _pumpHome(
      tester,
      venueController: _controllerOf(const [
        VenueModel(id: 'a', name: 'Solo Hall', location: 'L1', capacity: 10),
      ]),
    );
    await tester.pumpAndSettle();

    expect(find.byType(VenueHeroCard), findsOneWidget);
    expect(find.byType(VenueCard), findsOneWidget);
    expect(find.text('1 venue'), findsOneWidget);
  });

  testWidgets('VenueHeroCard does not show a heart favorite button', (
    tester,
  ) async {
    await _pumpHome(
      tester,
      venueController: _controllerOf(const [
        VenueModel(id: 'a', name: 'Alpha', location: 'L1', capacity: 10),
      ]),
    );
    await tester.pumpAndSettle();

    final heroFinder = find.byType(VenueHeroCard);
    expect(heroFinder, findsOneWidget);
    expect(
      find.descendant(
        of: heroFinder,
        matching: find.byIcon(Icons.favorite_border_rounded),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: heroFinder,
        matching: find.byIcon(Icons.favorite_rounded),
      ),
      findsNothing,
    );
  });

  testWidgets('cards display "Capacity unavailable" when capacity <= 0', (
    tester,
  ) async {
    await _pumpHome(
      tester,
      venueController: _controllerOf(const [
        VenueModel(id: 'a', name: 'Alpha', location: 'L1', capacity: 0),
        VenueModel(id: 'b', name: 'Beta', location: 'L2', capacity: -5),
      ]),
    );
    await tester.pumpAndSettle();

    // Appears once on the hero card (Alpha) and once on the compact card (Beta).
    expect(find.text('Capacity unavailable'), findsNWidgets(2));
    expect(find.textContaining('guests'), findsNothing);
  });

  testWidgets('tapping hero and list cards navigates to VenueDetailsView', (
    tester,
  ) async {
    await _pumpHome(
      tester,
      venueController: _controllerOf(const [
        VenueModel(id: 'a', name: 'Alpha', location: 'L1', capacity: 10),
        VenueModel(id: 'b', name: 'Beta', location: 'L2', capacity: 20),
      ]),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(VenueCard));
    await tester.pumpAndSettle();
    expect(find.byType(VenueDetailsView), findsOneWidget);
    expect(find.text('Beta'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(VenueDetailsView), findsNothing);
    expect(find.byType(CustomerHomeView), findsOneWidget);

    await tester.tapAt(tester.getCenter(find.byType(VenueHeroCard)));
    await tester.pumpAndSettle();
    expect(find.byType(VenueDetailsView), findsOneWidget);
    expect(find.text('Alpha'), findsOneWidget);
  });

  testWidgets('AC-3: shows exact empty message when no venues exist', (
    tester,
  ) async {
    await _pumpHome(tester, venueController: _controllerOf(const []));
    await tester.pumpAndSettle();

    expect(find.text('No venues are available yet'), findsOneWidget);
    expect(find.byType(RefreshIndicator), findsOneWidget);
    expect(find.text('Find a venue for'), findsOneWidget);
  });

  testWidgets('AC-2: pull-to-refresh shows updated venue details', (
    tester,
  ) async {
    var fetches = 0;
    final controller = VenueController(
      fetcher: () async {
        fetches++;
        return fetches == 1
            ? const [
                VenueModel(
                  id: 'v1',
                  name: 'Royal Hall',
                  location: 'Old City',
                  capacity: 200,
                ),
              ]
            : const [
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
    expect(find.text('Royal Hall'), findsWidgets);
    expect(find.text('Old City'), findsWidgets);
    expect(find.text('Up to 200 guests'), findsWidgets);

    await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();

    expect(fetches, 2);
    expect(find.text('Royal Hall Grand'), findsWidgets);
    expect(find.text('New District'), findsWidgets);
    expect(find.text('Up to 280 guests'), findsWidgets);
    expect(find.text('Royal Hall'), findsNothing);
  });

  testWidgets('AC-4: offline error state and Retry recovery', (tester) async {
    var attempt = 0;
    final controller = VenueController(
      fetcher: () async {
        attempt++;
        if (attempt == 1) throw const VenueFailure.network();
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

    expect(find.byType(VenuesOfflineView), findsOneWidget);
    expect(find.text('Could not load venues'), findsOneWidget);
    expect(find.text('Check your connection and try again.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    // Header and headline are hidden; the nav bar stays visible.
    expect(find.text('Find a venue for'), findsNothing);
    expect(find.text('Hamza Barakat'), findsNothing);
    expect(find.text('Venues'), findsOneWidget);
    expect(find.byTooltip('Profile'), findsOneWidget);
    expect(find.byType(VenueHeroCard), findsNothing);
    expect(find.text('No venues are available yet'), findsNothing);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(attempt, 2);
    expect(find.text('Skyline Lounge'), findsWidgets);
    expect(find.byType(VenuesOfflineView), findsNothing);
    expect(find.text('Hamza Barakat'), findsOneWidget);
  });

  testWidgets(
    'non-network errors surface distinct messages with working Retry',
    (tester) async {
      final cases = <({Object error, String expectedMessage, IconData icon})>[
        (
          error: const VenueFailure(
            code: 'permission-denied',
            message: 'You do not have permission to access venues',
          ),
          expectedMessage: 'You do not have permission to access venues',
          icon: Icons.lock_outline_rounded,
        ),
        (
          error: const VenueFailure(
            code: 'unauthenticated',
            message: 'Please sign in again',
          ),
          expectedMessage: 'Please sign in again',
          icon: Icons.lock_outline_rounded,
        ),
        (
          error: StateError('boom'),
          expectedMessage: 'An unexpected error occurred',
          icon: Icons.error_outline_rounded,
        ),
      ];

      for (final testCase in cases) {
        var attempt = 0;
        final controller = VenueController(
          fetcher: () async {
            attempt++;
            if (attempt == 1) throw testCase.error;
            return const [
              VenueModel(
                id: 'v1',
                name: 'Recovered Hall',
                location: 'Central',
                capacity: 120,
              ),
            ];
          },
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await _pumpHome(tester, venueController: controller);
        await tester.pumpAndSettle();

        expect(find.byType(VenuesOfflineView), findsOneWidget);
        expect(find.text('Could not load venues'), findsOneWidget);
        expect(find.text(testCase.expectedMessage), findsOneWidget);
        expect(find.text('Check your connection and try again.'), findsNothing);
        expect(find.byIcon(testCase.icon), findsOneWidget);
        expect(find.text('Retry'), findsOneWidget);

        await tester.tap(find.text('Retry'));
        await tester.pumpAndSettle();

        expect(attempt, 2);
        expect(find.text('Recovered Hall'), findsWidgets);
        expect(find.byType(VenuesOfflineView), findsNothing);
      }

      final rawController = _RawThrowingVenueController();
      await tester.pumpWidget(const SizedBox.shrink());
      await _pumpHome(tester, venueController: rawController);
      await tester.pumpAndSettle();

      expect(find.byType(VenuesOfflineView), findsOneWidget);
      expect(find.text('Could not load venues'), findsOneWidget);
      expect(find.text('An unexpected error occurred'), findsOneWidget);
      expect(find.text('Check your connection and try again.'), findsNothing);
      expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(rawController.attempts, 2);
      expect(find.text('Recovered Hall'), findsWidgets);
      expect(find.byType(VenuesOfflineView), findsNothing);
    },
  );

  testWidgets('bottom nav: Bookings and Favorites show coming-soon notices', (
    tester,
  ) async {
    await _pumpHome(tester, venueController: _controllerOf(const []));
    await tester.pumpAndSettle();

    expect(find.text('Venues'), findsOneWidget);

    await tester.tap(find.byTooltip('Bookings'));
    await tester.pump();
    expect(find.text('Bookings coming soon'), findsOneWidget);

    await tester.tap(find.byTooltip('Favorites'));
    await tester.pump();
    expect(find.text('Favorites coming soon'), findsOneWidget);
    expect(find.text('Bookings coming soon'), findsNothing);
  });

  testWidgets('Profile sheet shows user details and Sign out works', (
    tester,
  ) async {
    final auth = _StubAuthController();
    await _pumpHome(
      tester,
      authController: auth,
      venueController: _controllerOf(const []),
    );
    await tester.pumpAndSettle();

    expect(find.text('user'), findsNothing);
    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('hamza@venueease.com'), findsOneWidget);
    expect(find.text('user'), findsOneWidget);
    expect(find.text('Hamza Barakat'), findsNWidgets(2));

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(auth.signOutCalls, 1);
    expect(find.byType(LoginView), findsOneWidget);
  });

  testWidgets('VenueCard and VenueHeroCard invoke optional onTap', (
    tester,
  ) async {
    configureTestViewport(tester);
    const venue = VenueModel(
      id: 'v_tap',
      name: 'Tap Hall',
      location: 'Center',
      capacity: 50,
    );
    var cardTaps = 0;
    var heroTaps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              VenueCard(venue: venue, onTap: () => cardTaps++),
              VenueHeroCard(venue: venue, onTap: () => heroTaps++),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.byType(VenueCard));
    await tester.tapAt(tester.getCenter(find.byType(VenueHeroCard)));
    expect(cardTaps, 1);
    expect(heroTaps, 1);
  });
}
