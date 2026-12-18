import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:venue_ease/controllers/venue_controller.dart';
import 'package:venue_ease/models/venue_failure.dart';
import 'package:venue_ease/models/venue_model.dart';
import 'package:venue_ease/views/venue_details_view.dart';

import 'helpers/tiny_image_asset_bundle.dart';

class _RawThrowingRefreshController extends VenueController {
  @override
  Future<VenueModel?> fetchVenueById(String venueId) async {
    throw StateError('raw refresh error');
  }
}

Future<void> _pumpDetails(
  WidgetTester tester, {
  required VenueModel venue,
  VenueController? controller,
}) async {
  configureTestViewport(tester);
  await tester.pumpWidget(
    DefaultAssetBundle(
      bundle: TinyImageAssetBundle.instance,
      child: MaterialApp(
        home: VenueDetailsView(venue: venue, venueController: controller),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'AC-2: renders photo, name, location, capacity, description, price, and amenities without favorite button',
    (tester) async {
      const venue = VenueModel(
        id: 'v1',
        name: 'Olive Grove Hall',
        location: 'Rimal, Gaza',
        capacity: 350,
        photoUrl: 'https://cdn.example.com/olive.png',
        description: 'A bright limestone hall with tall windows and a private garden entrance.',
        pricePerHour: 150.0,
        amenities: ['WiFi', 'Stage', 'Catering Kitchen'],
      );

      await _pumpDetails(tester, venue: venue);

      expect(find.text('Event venue'), findsOneWidget);
      expect(find.text('Olive Grove Hall'), findsOneWidget);
      expect(find.text('350 guests'), findsOneWidget);
      expect(find.text('Capacity'), findsOneWidget);
      expect(find.text('Rimal, Gaza'), findsOneWidget);
      expect(find.text('Location'), findsOneWidget);
      expect(find.text(r'$150 / hr'), findsOneWidget);
      expect(find.text('Price per hour'), findsOneWidget);
      expect(
        find.text(
          'A bright limestone hall with tall windows and a private garden entrance.',
        ),
        findsOneWidget,
      );
      expect(find.text('Amenities'), findsOneWidget);
      expect(find.text('WiFi'), findsOneWidget);
      expect(find.text('Stage'), findsOneWidget);
      expect(find.text('Catering Kitchen'), findsOneWidget);

      final image = tester.widget<Image>(find.byType(Image));
      expect(
        (image.image as NetworkImage).url,
        'https://cdn.example.com/olive.png',
      );
      expect(tester.takeException(), isNull);

      // No favorite/heart button should be rendered.
      expect(find.byIcon(Icons.favorite_border_rounded), findsNothing);
      expect(find.byIcon(Icons.favorite_rounded), findsNothing);
      expect(find.byIcon(Icons.favorite), findsNothing);
    },
  );

  testWidgets('formats fractional hourly prices with two decimals', (
    tester,
  ) async {
    const venue = VenueModel(
      id: 'v_dec',
      name: 'Cedar Suite',
      location: 'West Wing',
      capacity: 60,
      pricePerHour: 275.5,
    );

    await _pumpDetails(tester, venue: venue);

    expect(find.text(r'$275.50 / hr'), findsOneWidget);
  });

  testWidgets(
    'AC-3 & fallbacks: handles missing/invalid photo, zero capacity, zero price, and empty fields safely',
    (tester) async {
      const emptyPhotoVenue = VenueModel(
        id: 'v_empty',
        name: '',
        location: '',
        capacity: 0,
        photoUrl: '',
        description: '',
        pricePerHour: 0.0,
        amenities: [],
      );

      await _pumpDetails(tester, venue: emptyPhotoVenue);

      expect(find.text('Untitled venue'), findsOneWidget);
      expect(find.text('Capacity unavailable'), findsOneWidget);
      expect(find.text('Location unavailable'), findsOneWidget);
      expect(find.text('Price unavailable'), findsOneWidget);
      expect(find.text('Free'), findsNothing);
      expect(find.textContaining(r'$0'), findsNothing);
      expect(find.text('No description available'), findsOneWidget);
      expect(find.text('No amenities listed'), findsOneWidget);
      expect(find.byIcon(Icons.apartment_rounded), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Invalid/failing network URL falls back cleanly without crashing.
      const brokenPhotoVenue = VenueModel(
        id: 'v_broken',
        name: 'Broken Image Hall',
        location: 'North',
        capacity: 50,
        photoUrl: 'https://cdn.example.com/missing.jpg',
        pricePerHour: -10,
      );
      await _pumpDetails(tester, venue: brokenPhotoVenue);

      expect(find.text('Price unavailable'), findsOneWidget);
      expect(find.text('Free'), findsNothing);
      expect(find.byIcon(Icons.apartment_rounded), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'AC-4: Check Availability and Request Booking show Sprint 3 notices',
    (tester) async {
      const venue = VenueModel(
        id: 'v1',
        name: 'Olive Grove Hall',
        location: 'Rimal, Gaza',
        capacity: 350,
        pricePerHour: 150,
      );

      await _pumpDetails(tester, venue: venue);

      expect(find.text('Check Availability'), findsOneWidget);
      expect(find.text('Request Booking'), findsOneWidget);

      await tester.tap(find.text('Check Availability'));
      await tester.pump();
      expect(
        find.text('Check Availability is coming in Sprint 3'),
        findsOneWidget,
      );

      await tester.tap(find.text('Request Booking'));
      await tester.pump();
      expect(
        find.text('Request Booking is coming in Sprint 3'),
        findsOneWidget,
      );
      expect(
        find.text('Check Availability is coming in Sprint 3'),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('AC-5: tapping Back pops smoothly to previous screen', (
    tester,
  ) async {
    configureTestViewport(tester);
    const venue = VenueModel(
      id: 'v1',
      name: 'Olive Grove Hall',
      location: 'Rimal, Gaza',
      capacity: 350,
    );

    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: TinyImageAssetBundle.instance,
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const VenueDetailsView(venue: venue),
                      ),
                    );
                  },
                  child: const Text('Open Details'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Details'));
    await tester.pumpAndSettle();
    expect(find.byType(VenueDetailsView), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(VenueDetailsView), findsNothing);
    expect(find.text('Open Details'), findsOneWidget);
  });

  testWidgets('pull-to-refresh updates venue details on success', (
    tester,
  ) async {
    const initialVenue = VenueModel(
      id: 'v1',
      name: 'Royal Hall',
      location: 'Old City',
      capacity: 200,
      pricePerHour: 100,
      description: 'Original description.',
      amenities: ['WiFi'],
    );
    const updatedVenue = VenueModel(
      id: 'v1',
      name: 'Royal Hall Grand',
      location: 'New District',
      capacity: 280,
      pricePerHour: 175.5,
      description: 'Renovated description.',
      amenities: ['WiFi', 'Lighting Rig'],
    );

    String? requestedId;
    final controller = VenueController(
      venueByIdFetcher: (id) async {
        requestedId = id;
        return updatedVenue;
      },
    );

    await _pumpDetails(tester, venue: initialVenue, controller: controller);
    expect(find.text('Royal Hall'), findsOneWidget);

    await tester.fling(
      find.byType(SingleChildScrollView),
      const Offset(0, 300),
      1000,
    );
    await tester.pumpAndSettle();

    expect(requestedId, 'v1');
    expect(find.text('Royal Hall Grand'), findsOneWidget);
    expect(find.text('New District'), findsOneWidget);
    expect(find.text('280 guests'), findsOneWidget);
    expect(find.text(r'$175.50 / hr'), findsOneWidget);
    expect(find.text('Renovated description.'), findsOneWidget);
    expect(find.text('Lighting Rig'), findsOneWidget);
  });

  testWidgets(
    'pull-to-refresh preserves displayed details and shows snackbar on null or errors',
    (tester) async {
      const venue = VenueModel(
        id: 'v1',
        name: 'Emerald Hall',
        location: 'East Wing',
        capacity: 140,
        pricePerHour: 120,
      );

      // Case 1: null (removed)
      await _pumpDetails(
        tester,
        venue: venue,
        controller: VenueController(venueByIdFetcher: (_) async => null),
      );
      await tester.fling(
        find.byType(SingleChildScrollView),
        const Offset(0, 300),
        1000,
      );
      await tester.pumpAndSettle();
      expect(find.text('Emerald Hall'), findsOneWidget);
      expect(find.text('This venue is no longer available'), findsOneWidget);

      // Case 2: VenueFailure
      await tester.pumpWidget(const SizedBox.shrink());
      await _pumpDetails(
        tester,
        venue: venue,
        controller: VenueController(
          venueByIdFetcher: (_) async => throw const VenueFailure.network(),
        ),
      );
      await tester.fling(
        find.byType(SingleChildScrollView),
        const Offset(0, 300),
        1000,
      );
      await tester.pumpAndSettle();
      expect(find.text('Emerald Hall'), findsOneWidget);
      expect(
        find.text('Could not load venues. Check your connection and try again'),
        findsOneWidget,
      );

      // Case 3: unexpected non-VenueFailure error
      await tester.pumpWidget(const SizedBox.shrink());
      await _pumpDetails(
        tester,
        venue: venue,
        controller: _RawThrowingRefreshController(),
      );
      await tester.fling(
        find.byType(SingleChildScrollView),
        const Offset(0, 300),
        1000,
      );
      await tester.pumpAndSettle();
      expect(find.text('Emerald Hall'), findsOneWidget);
      expect(find.text('An unexpected error occurred'), findsOneWidget);
    },
  );
}
