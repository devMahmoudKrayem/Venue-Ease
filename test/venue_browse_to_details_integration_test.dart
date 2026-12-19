import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:venue_ease/controllers/auth_controller.dart';
import 'package:venue_ease/controllers/venue_controller.dart';
import 'package:venue_ease/models/user_model.dart';
import 'package:venue_ease/models/venue_model.dart';
import 'package:venue_ease/views/customer_home_view.dart';
import 'package:venue_ease/views/venue_details_view.dart';
import 'package:venue_ease/views/widgets/venue_card.dart';

import 'helpers/tiny_image_asset_bundle.dart';

class _StubAuthController extends AuthController {
  @override
  Future<void> signOut() async {}
}

void main() {
  testWidgets(
    'End-to-end: browse venues -> open details -> pull-to-refresh -> action placeholders -> back to list',
    (tester) async {
      configureTestViewport(tester);

      final venues = [
        VenueModel(
          id: 'v_hero',
          name: 'Olive Grove Hall',
          location: 'Rimal, Gaza',
          capacity: 350,
          photoUrl: 'https://cdn.example.com/olive.png',
          description: 'Bright limestone hall with private garden entrance.',
          pricePerHour: 150,
          amenities: const ['WiFi', 'Garden'],
          updatedAt: DateTime.utc(2026, 4, 10),
        ),
        VenueModel(
          id: 'v_compact',
          name: 'Cedar Boardroom',
          location: 'Business Park',
          capacity: 40,
          description: 'Quiet executive meeting room.',
          pricePerHour: 95.5,
          amenities: const ['Projector'],
          updatedAt: DateTime.utc(2026, 4, 9),
        ),
      ];

      final refreshedHero = VenueModel(
        id: 'v_hero',
        name: 'Olive Grove Hall (Updated)',
        location: 'Rimal, Gaza',
        capacity: 380,
        photoUrl: 'https://cdn.example.com/olive.png',
        description: 'Bright limestone hall with newly expanded terrace.',
        pricePerHour: 165,
        amenities: const ['WiFi', 'Garden', 'Sound System'],
        updatedAt: DateTime.utc(2026, 4, 11),
      );

      final controller = VenueController(
        fetcher: () async => venues,
        venueByIdFetcher: (id) async {
          if (id == 'v_hero') return refreshedHero;
          return venues.firstWhere((v) => v.id == id);
        },
      );

      final customer = UserModel(
        uid: 'u1',
        firstName: 'Hamza',
        lastName: 'Barakat',
        email: 'hamza@venueease.com',
        role: 'user',
      );

      await tester.pumpWidget(
        DefaultAssetBundle(
          bundle: TinyImageAssetBundle.instance,
          child: MaterialApp(
            home: CustomerHomeView(
              user: customer,
              authController: _StubAuthController(),
              venueController: controller,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Venue list renders both hero and compact card.
      expect(find.byType(VenueHeroCard), findsOneWidget);
      expect(find.byType(VenueCard), findsOneWidget);

      // 2. Tap hero card -> opens VenueDetailsView with full details.
      await tester.tapAt(tester.getCenter(find.byType(VenueHeroCard)));
      await tester.pumpAndSettle();

      expect(find.byType(VenueDetailsView), findsOneWidget);
      expect(find.text('Olive Grove Hall'), findsOneWidget);
      expect(find.text('350 guests'), findsOneWidget);
      expect(find.text(r'$150 / hr'), findsOneWidget);
      expect(
        find.text('Bright limestone hall with private garden entrance.'),
        findsOneWidget,
      );
      expect(find.text('Garden'), findsOneWidget);

      // 3. Pull-to-refresh inside VenueDetailsView updates details.
      await tester.fling(
        find.byType(SingleChildScrollView),
        const Offset(0, 300),
        1000,
      );
      await tester.pumpAndSettle();

      expect(find.text('Olive Grove Hall (Updated)'), findsOneWidget);
      expect(find.text('380 guests'), findsOneWidget);
      expect(find.text(r'$165 / hr'), findsOneWidget);
      expect(find.text('Sound System'), findsOneWidget);

      // 4. Tap Check Availability action placeholder.
      await tester.tap(find.text('Check Availability'));
      await tester.pump();
      expect(
        find.text('Check Availability is coming in Sprint 3'),
        findsOneWidget,
      );

      expect(find.text('Request Booking'), findsNothing);

      // 5. Tap Back -> returns cleanly to CustomerHomeView with list intact.
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      expect(find.byType(VenueDetailsView), findsNothing);
      expect(find.byType(CustomerHomeView), findsOneWidget);
      expect(find.byType(VenueHeroCard), findsOneWidget);
      expect(find.byType(VenueCard), findsOneWidget);
      expect(find.text('Olive Grove Hall (Updated)'), findsOneWidget);
      expect(find.text('Olive Grove Hall'), findsNothing);
      expect(find.text('Up to 380 guests'), findsOneWidget);

      // 6. Tap compact VenueCard -> opens VenueDetailsView for Cedar Boardroom.
      await tester.tap(find.byType(VenueCard));
      await tester.pumpAndSettle();

      expect(find.byType(VenueDetailsView), findsOneWidget);
      expect(find.text('Cedar Boardroom'), findsOneWidget);
      expect(find.text('Business Park'), findsOneWidget);
      expect(find.text('40 guests'), findsOneWidget);
      expect(find.text(r'$95.50 / hr'), findsOneWidget);
      expect(find.text('Quiet executive meeting room.'), findsOneWidget);
      expect(find.text('Projector'), findsOneWidget);

      // 7. Tap Back again -> returns cleanly to CustomerHomeView.
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      expect(find.byType(VenueDetailsView), findsNothing);
      expect(find.byType(CustomerHomeView), findsOneWidget);
    },
  );
}
