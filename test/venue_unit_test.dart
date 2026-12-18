import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:venue_ease/controllers/venue_controller.dart';
import 'package:venue_ease/models/venue_failure.dart';
import 'package:venue_ease/models/venue_model.dart';

// ignore: subtype_of_sealed_class
class _FakeQueryDocumentSnapshot
    implements QueryDocumentSnapshot<Map<String, dynamic>> {
  @override
  final String id;
  final Map<String, dynamic> _data;

  _FakeQueryDocumentSnapshot(this.id, this._data);

  @override
  Map<String, dynamic> data() => _data;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _FakeQuerySnapshot implements QuerySnapshot<Map<String, dynamic>> {
  @override
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs;

  _FakeQuerySnapshot(this.docs);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _FakeDocumentSnapshot implements DocumentSnapshot<Map<String, dynamic>> {
  @override
  final String id;
  @override
  final bool exists;
  final Map<String, dynamic>? _data;

  _FakeDocumentSnapshot(this.id, this._data, {this.exists = true});

  @override
  Map<String, dynamic>? data() => _data;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _FakeDocumentReference
    implements DocumentReference<Map<String, dynamic>> {
  final String docId;
  final Future<DocumentSnapshot<Map<String, dynamic>>> Function(
    String id,
    GetOptions? options,
  )
  onGet;

  _FakeDocumentReference(this.docId, this.onGet);

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([GetOptions? options]) =>
      onGet(docId, options);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _FakeCollectionReference
    implements CollectionReference<Map<String, dynamic>> {
  final Future<QuerySnapshot<Map<String, dynamic>>> Function(
    GetOptions? options,
  )?
  onGet;
  final Future<DocumentSnapshot<Map<String, dynamic>>> Function(
    String id,
    GetOptions? options,
  )?
  onGetDoc;

  _FakeCollectionReference({this.onGet, this.onGetDoc});

  @override
  Future<QuerySnapshot<Map<String, dynamic>>> get([GetOptions? options]) =>
      onGet!(options);

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      _FakeDocumentReference(path ?? '', onGetDoc!);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeFirestore implements FirebaseFirestore {
  final Future<QuerySnapshot<Map<String, dynamic>>> Function(
    GetOptions? options,
  )?
  onGetVenues;
  final Future<DocumentSnapshot<Map<String, dynamic>>> Function(
    String id,
    GetOptions? options,
  )?
  onGetVenueById;

  _FakeFirestore(this.onGetVenues, {this.onGetVenueById});

  @override
  CollectionReference<Map<String, dynamic>> collection(String collectionPath) {
    expect(collectionPath, 'venues');
    return _FakeCollectionReference(
      onGet: onGetVenues,
      onGetDoc: onGetVenueById,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('VenueModel', () {
    test('fromMap parses all fields and Timestamp dates', () {
      final created = DateTime.utc(2026, 4, 1, 10, 0);
      final updated = DateTime.utc(2026, 4, 2, 12, 30);

      final venue = VenueModel.fromMap('venue_1', {
        'name': '  Grand Ballroom  ',
        'location': '  Downtown Amman ',
        'capacity': 350,
        'photoUrl': ' https://example.com/ballroom.jpg ',
        'description': ' Spacious hall with chandelier lighting. ',
        'pricePerHour': 275.5,
        'amenities': [' WiFi ', '', '   ', 'Parking', 42],
        'createdAt': Timestamp.fromDate(created),
        'updatedAt': Timestamp.fromDate(updated),
      });

      expect(venue.id, 'venue_1');
      expect(venue.name, 'Grand Ballroom');
      expect(venue.location, 'Downtown Amman');
      expect(venue.capacity, 350);
      expect(venue.photoUrl, 'https://example.com/ballroom.jpg');
      expect(venue.description, 'Spacious hall with chandelier lighting.');
      expect(venue.pricePerHour, 275.5);
      expect(venue.amenities, ['WiFi', 'Parking']);
      expect(venue.createdAt, created.toLocal());
      expect(venue.updatedAt, updated.toLocal());
    });

    test('fromMap handles numeric strings, nums, DateTime, ISO strings, and defaults', () {
      final iso = '2026-04-03T08:15:00.000Z';
      final dt = DateTime.utc(2026, 4, 4, 9, 0);

      final fromStrings = VenueModel.fromMap('v2', {
        'name': 'Boardroom A',
        'location': 'Business Park',
        'capacity': ' 45 ',
        'pricePerHour': '120.75',
        'createdAt': iso,
        'updatedAt': dt,
      });

      expect(fromStrings.capacity, 45);
      expect(fromStrings.pricePerHour, 120.75);
      expect(fromStrings.createdAt, DateTime.parse(iso));
      expect(fromStrings.updatedAt, dt);

      final fromNums = VenueModel.fromMap('v3', {
        'capacity': 80.0,
        'pricePerHour': 90,
        'createdAt': 'not-a-date',
        'amenities': 'not-a-list',
      });

      expect(fromNums.capacity, 80);
      expect(fromNums.pricePerHour, 90.0);
      expect(fromNums.createdAt, isNull);
      expect(fromNums.amenities, isEmpty);

      final fromDecimalString = VenueModel.fromMap('v4', {
        'capacity': '25.0',
        'pricePerHour': 'invalid',
      });
      expect(fromDecimalString.capacity, 25);
      expect(fromDecimalString.pricePerHour, 0.0);

      final defaults = VenueModel.fromMap('v5', {});
      expect(defaults.name, '');
      expect(defaults.location, '');
      expect(defaults.capacity, 0);
      expect(defaults.photoUrl, '');
      expect(defaults.description, '');
      expect(defaults.pricePerHour, 0.0);
      expect(defaults.amenities, isEmpty);
      expect(defaults.createdAt, isNull);
      expect(defaults.updatedAt, isNull);
    });

    test('fromMap rejects negative, zero, fractional, and non-finite capacity and negative/non-finite pricePerHour', () {
      for (final badCapacity in [
        -10,
        -5.0,
        '-3',
        0,
        0.0,
        '0',
        25.5,
        '12.3',
        double.nan,
        double.infinity,
        double.negativeInfinity,
        'NaN',
        'Infinity',
        true,
      ]) {
        final venue = VenueModel.fromMap('cap_bad', {'capacity': badCapacity});
        expect(venue.capacity, 0, reason: 'capacity=$badCapacity');
      }

      for (final badPrice in [
        -1,
        -0.01,
        '-25.5',
        double.nan,
        double.infinity,
        double.negativeInfinity,
        'NaN',
        'Infinity',
        false,
      ]) {
        final venue = VenueModel.fromMap('price_bad', {
          'pricePerHour': badPrice,
        });
        expect(venue.pricePerHour, 0.0, reason: 'pricePerHour=$badPrice');
      }

      expect(
        VenueModel.fromMap('p_zero', {'pricePerHour': 0}).pricePerHour,
        0.0,
      );
      expect(
        VenueModel.fromMap('p_neg_zero', {'pricePerHour': -0.0}).pricePerHour,
        0.0,
      );
    });

    test('toMap serializes all fields and round-trips through fromMap', () {
      final created = DateTime.utc(2026, 4, 1, 10, 0);
      final updated = DateTime.utc(2026, 4, 2, 12, 30);
      final original = VenueModel(
        id: 'venue_rt',
        name: 'Cedar Hall',
        location: 'West Wing',
        capacity: 150,
        photoUrl: 'https://example.com/cedar.jpg',
        description: 'Bright conference hall.',
        pricePerHour: 180.0,
        amenities: const ['Projector', 'Stage'],
        createdAt: created,
        updatedAt: updated,
      );

      final map = original.toMap();
      expect(map['name'], 'Cedar Hall');
      expect(map['location'], 'West Wing');
      expect(map['capacity'], 150);
      expect(map['photoUrl'], 'https://example.com/cedar.jpg');
      expect(map['description'], 'Bright conference hall.');
      expect(map['pricePerHour'], 180.0);
      expect(map['amenities'], ['Projector', 'Stage']);
      expect(map['createdAt'], Timestamp.fromDate(created));
      expect(map['updatedAt'], Timestamp.fromDate(updated));

      final restored = VenueModel.fromMap('venue_rt', map);
      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.location, original.location);
      expect(restored.capacity, original.capacity);
      expect(restored.photoUrl, original.photoUrl);
      expect(restored.description, original.description);
      expect(restored.pricePerHour, original.pricePerHour);
      expect(restored.amenities, original.amenities);
      expect(restored.createdAt, created.toLocal());
      expect(restored.updatedAt, updated.toLocal());
    });
  });

  group('VenueFailure', () {
    test('network failure exposes exact AC-4 message and toString', () {
      const failure = VenueFailure.network();
      expect(failure.isNetworkError, isTrue);
      expect(
        failure.message,
        'Could not load venues. Check your connection and try again',
      );
      expect(
        failure.toString(),
        'VenueFailure(network-error): Could not load venues. Check your connection and try again',
      );
    });
  });

  group('VenueController.fetchVenues', () {
    test('reads from Firestore collection venues with Source.server and sorts results', () async {
      GetOptions? capturedOptions;
      final firestore = _FakeFirestore((options) async {
        capturedOptions = options;
        return _FakeQuerySnapshot([
          _FakeQueryDocumentSnapshot('v_old', {
            'name': 'Zebra Room',
            'location': 'Floor 1',
            'capacity': 40,
            'createdAt': Timestamp.fromDate(DateTime.utc(2026, 4, 1)),
          }),
          _FakeQueryDocumentSnapshot('v_new', {
            'name': 'Alpha Hall',
            'location': 'Floor 2',
            'capacity': 200,
            'createdAt': Timestamp.fromDate(DateTime.utc(2026, 4, 1)),
            'updatedAt': Timestamp.fromDate(DateTime.utc(2026, 4, 5)),
          }),
          _FakeQueryDocumentSnapshot('v_nodate_b', {
            'name': 'Beta Lounge',
            'location': 'Rooftop',
            'capacity': 60,
          }),
          _FakeQueryDocumentSnapshot('v_nodate_a', {
            'name': 'Arcadia Suite',
            'location': 'Mezzanine',
            'capacity': 25,
          }),
        ]);
      });

      final controller = VenueController(firestore: firestore);
      final venues = await controller.fetchVenues();

      expect(capturedOptions?.source, Source.server);
      expect(venues.map((v) => v.id).toList(), [
        'v_new',
        'v_old',
        'v_nodate_a',
        'v_nodate_b',
      ]);
    });

    test('returns empty list when collection has no venues', () async {
      final controller = VenueController(
        firestore: _FakeFirestore((_) async => _FakeQuerySnapshot(const [])),
      );
      expect(await controller.fetchVenues(), isEmpty);
    });

    test('returns latest server data across consecutive refreshes', () async {
      var callCount = 0;
      final controller = VenueController(
        fetcher: () async {
          callCount++;
          if (callCount == 1) {
            return [
              const VenueModel(
                id: 'v1',
                name: 'Emerald Hall',
                location: 'East Wing',
                capacity: 120,
              ),
            ];
          }
          return [
            const VenueModel(
              id: 'v1',
              name: 'Emerald Hall Renovated',
              location: 'East Wing',
              capacity: 180,
            ),
          ];
        },
      );

      final first = await controller.fetchVenues();
      expect(first.single.name, 'Emerald Hall');
      expect(first.single.capacity, 120);

      final refreshed = await controller.fetchVenues();
      expect(refreshed.single.name, 'Emerald Hall Renovated');
      expect(refreshed.single.capacity, 180);
    });

    test('maps Firestore network/unavailable errors to AC-4 VenueFailure', () async {
      for (final code in [
        'unavailable',
        'deadline-exceeded',
        'network-request-failed',
      ]) {
        final controller = VenueController(
          firestore: _FakeFirestore(
            (_) async =>
                throw FirebaseException(plugin: 'cloud_firestore', code: code),
          ),
        );

        await expectLater(
          controller.fetchVenues(),
          throwsA(
            isA<VenueFailure>()
                .having((e) => e.isNetworkError, 'isNetworkError', isTrue)
                .having(
                  (e) => e.message,
                  'message',
                  'Could not load venues. Check your connection and try again',
                ),
          ),
        );
      }
    });

    test('maps TimeoutException, SocketException, and hanging fetch to AC-4 VenueFailure', () async {
      final socketController = VenueController(
        fetcher: () async => throw const SocketException('No route to host'),
      );
      await expectLater(
        socketController.fetchVenues(),
        throwsA(
          isA<VenueFailure>()
              .having((e) => e.isNetworkError, 'isNetworkError', isTrue)
              .having(
                (e) => e.message,
                'message',
                'Could not load venues. Check your connection and try again',
              ),
        ),
      );

      final timeoutController = VenueController(
        fetcher: () async => throw TimeoutException('Timed out'),
      );
      await expectLater(
        timeoutController.fetchVenues(),
        throwsA(
          isA<VenueFailure>().having((e) => e.isNetworkError, 'net', isTrue),
        ),
      );

      final slowController = VenueController(
        timeout: const Duration(milliseconds: 20),
        fetcher: () async {
          await Future<void>.delayed(const Duration(milliseconds: 100));
          return const [];
        },
      );
      await expectLater(
        slowController.fetchVenues(),
        throwsA(
          isA<VenueFailure>().having((e) => e.isNetworkError, 'net', isTrue),
        ),
      );
    });

    test('maps permission-denied, unauthenticated, and unknown FirebaseException without exposing raw details', () async {
      final permissionController = VenueController(
        firestore: _FakeFirestore(
          (_) async => throw FirebaseException(
            plugin: 'cloud_firestore',
            code: 'permission-denied',
            message: 'Missing or insufficient permissions.',
          ),
        ),
      );
      await expectLater(
        permissionController.fetchVenues(),
        throwsA(
          isA<VenueFailure>()
              .having((e) => e.code, 'code', 'permission-denied')
              .having((e) => e.isNetworkError, 'isNetworkError', isFalse)
              .having(
                (e) => e.message,
                'message',
                'You do not have permission to access venues',
              ),
        ),
      );

      final unauthController = VenueController(
        firestore: _FakeFirestore(
          (_) async => throw FirebaseException(
            plugin: 'cloud_firestore',
            code: 'unauthenticated',
            message: 'Request had invalid authentication credentials.',
          ),
        ),
      );
      await expectLater(
        unauthController.fetchVenues(),
        throwsA(
          isA<VenueFailure>()
              .having((e) => e.code, 'code', 'unauthenticated')
              .having((e) => e.isNetworkError, 'isNetworkError', isFalse)
              .having((e) => e.message, 'message', 'Please sign in again'),
        ),
      );

      final defaultController = VenueController(
        firestore: _FakeFirestore(
          (_) async => throw FirebaseException(
            plugin: 'cloud_firestore',
            code: 'internal',
            message: 'Sensitive internal backend stack trace',
          ),
        ),
      );
      await expectLater(
        defaultController.fetchVenues(),
        throwsA(
          isA<VenueFailure>()
              .having((e) => e.code, 'code', 'internal')
              .having((e) => e.isNetworkError, 'isNetworkError', isFalse)
              .having(
                (e) => e.message,
                'message',
                'Could not load venues. Please try again',
              ),
        ),
      );
    });

    test(
      'maps unexpected non-Firebase errors to non-network unknown VenueFailure',
      () async {
        final controller = VenueController(
          fetcher: () async => throw StateError('unexpected boom'),
        );
        await expectLater(
          controller.fetchVenues(),
          throwsA(
            isA<VenueFailure>()
                .having((e) => e.code, 'code', 'unknown')
                .having((e) => e.isNetworkError, 'isNetworkError', isFalse)
                .having(
                  (e) => e.message,
                  'message',
                  'An unexpected error occurred',
                ),
          ),
        );
      },
    );
  });

  group('VenueController.fetchVenueById', () {
    test(
      'reads single venue document with Source.server and parses fields',
      () async {
        String? capturedId;
        GetOptions? capturedOptions;
        final controller = VenueController(
          firestore: _FakeFirestore(
            null,
            onGetVenueById: (id, options) async {
              capturedId = id;
              capturedOptions = options;
              return _FakeDocumentSnapshot('venue_42', {
                'name': 'Olive Grove Hall',
                'location': 'Rimal, Gaza',
                'capacity': 350,
                'pricePerHour': 220.5,
                'description': 'Limestone hall with garden entrance.',
                'amenities': ['WiFi', 'Stage'],
              });
            },
          ),
        );

        final venue = await controller.fetchVenueById(' venue_42 ');
        expect(capturedId, 'venue_42');
        expect(capturedOptions?.source, Source.server);
        expect(venue, isNotNull);
        expect(venue!.id, 'venue_42');
        expect(venue.name, 'Olive Grove Hall');
        expect(venue.location, 'Rimal, Gaza');
        expect(venue.capacity, 350);
        expect(venue.pricePerHour, 220.5);
        expect(venue.description, 'Limestone hall with garden entrance.');
        expect(venue.amenities, ['WiFi', 'Stage']);
      },
    );

    test(
      'returns null when document does not exist, data is null, or id is blank',
      () async {
        final missingController = VenueController(
          firestore: _FakeFirestore(
            null,
            onGetVenueById: (id, _) async =>
                _FakeDocumentSnapshot(id, null, exists: false),
          ),
        );
        expect(await missingController.fetchVenueById('missing_1'), isNull);
        expect(await missingController.fetchVenueById('   '), isNull);

        final nullDataController = VenueController(
          firestore: _FakeFirestore(
            null,
            onGetVenueById: (id, _) async =>
                _FakeDocumentSnapshot(id, null, exists: true),
          ),
        );
        expect(await nullDataController.fetchVenueById('empty_doc'), isNull);
      },
    );

    test(
      'supports venueByIdFetcher override and maps network/timeout errors',
      () async {
        final overrideController = VenueController(
          venueByIdFetcher: (id) async => VenueModel(
            id: id,
            name: 'Override Hall',
            location: 'Center',
            capacity: 80,
          ),
        );
        final found = await overrideController.fetchVenueById('v9');
        expect(found?.id, 'v9');
        expect(found?.name, 'Override Hall');

        for (final code in [
          'unavailable',
          'deadline-exceeded',
          'network-request-failed',
        ]) {
          final fbNetController = VenueController(
            firestore: _FakeFirestore(
              null,
              onGetVenueById: (_, _) async => throw FirebaseException(
                plugin: 'cloud_firestore',
                code: code,
              ),
            ),
          );
          await expectLater(
            fbNetController.fetchVenueById('v1'),
            throwsA(
              isA<VenueFailure>().having(
                (e) => e.isNetworkError,
                'net',
                isTrue,
              ),
            ),
          );
        }

        final socketController = VenueController(
          venueByIdFetcher: (_) async =>
              throw const SocketException('No internet'),
        );
        await expectLater(
          socketController.fetchVenueById('v1'),
          throwsA(
            isA<VenueFailure>().having((e) => e.isNetworkError, 'net', isTrue),
          ),
        );

        final slowController = VenueController(
          timeout: const Duration(milliseconds: 20),
          venueByIdFetcher: (_) async {
            await Future<void>.delayed(const Duration(milliseconds: 100));
            return null;
          },
        );
        await expectLater(
          slowController.fetchVenueById('v1'),
          throwsA(
            isA<VenueFailure>().having((e) => e.isNetworkError, 'net', isTrue),
          ),
        );
      },
    );

    test('maps permission-denied, unauthenticated, default Firebase, and unexpected errors', () async {
      final permissionController = VenueController(
        firestore: _FakeFirestore(
          null,
          onGetVenueById: (_, _) async => throw FirebaseException(
            plugin: 'cloud_firestore',
            code: 'permission-denied',
            message: 'Missing permissions',
          ),
        ),
      );
      await expectLater(
        permissionController.fetchVenueById('v1'),
        throwsA(
          isA<VenueFailure>()
              .having((e) => e.code, 'code', 'permission-denied')
              .having((e) => e.isNetworkError, 'net', isFalse)
              .having(
                (e) => e.message,
                'message',
                'You do not have permission to access venues',
              ),
        ),
      );

      final unauthController = VenueController(
        firestore: _FakeFirestore(
          null,
          onGetVenueById: (_, _) async => throw FirebaseException(
            plugin: 'cloud_firestore',
            code: 'unauthenticated',
          ),
        ),
      );
      await expectLater(
        unauthController.fetchVenueById('v1'),
        throwsA(
          isA<VenueFailure>()
              .having((e) => e.code, 'code', 'unauthenticated')
              .having((e) => e.isNetworkError, 'net', isFalse)
              .having((e) => e.message, 'message', 'Please sign in again'),
        ),
      );

      final defaultFbController = VenueController(
        firestore: _FakeFirestore(
          null,
          onGetVenueById: (_, _) async => throw FirebaseException(
            plugin: 'cloud_firestore',
            code: 'internal',
            message: 'Internal server trace',
          ),
        ),
      );
      await expectLater(
        defaultFbController.fetchVenueById('v1'),
        throwsA(
          isA<VenueFailure>()
              .having((e) => e.code, 'code', 'internal')
              .having((e) => e.isNetworkError, 'net', isFalse)
              .having(
                (e) => e.message,
                'message',
                'Could not load venues. Please try again',
              ),
        ),
      );

      final unexpectedController = VenueController(
        venueByIdFetcher: (_) async => throw StateError('unexpected'),
      );
      await expectLater(
        unexpectedController.fetchVenueById('v1'),
        throwsA(
          isA<VenueFailure>()
              .having((e) => e.code, 'code', 'unknown')
              .having((e) => e.isNetworkError, 'net', isFalse)
              .having(
                (e) => e.message,
                'message',
                'An unexpected error occurred',
              ),
        ),
      );
    });
  });
}
