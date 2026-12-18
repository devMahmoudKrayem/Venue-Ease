import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/venue_failure.dart';
import '../models/venue_model.dart';

/// Optional callback used to supply venues in unit and widget tests without
/// requiring `Firebase.initializeApp()`.
typedef VenueListFetcher = Future<List<VenueModel>> Function();

/// Optional callback used to supply a single venue by ID in unit and widget
/// tests without requiring `Firebase.initializeApp()`.
typedef VenueByIdFetcher = Future<VenueModel?> Function(String venueId);

/// Controller responsible for loading and sorting venues from Firestore.
class VenueController {
  static const Duration fetchTimeout = Duration(seconds: 10);

  final FirebaseFirestore? _firestoreOverride;
  final VenueListFetcher? _fetcherOverride;
  final VenueByIdFetcher? _venueByIdFetcherOverride;
  final Duration timeout;

  VenueController({
    FirebaseFirestore? firestore,
    VenueListFetcher? fetcher,
    VenueByIdFetcher? venueByIdFetcher,
    this.timeout = fetchTimeout,
  }) : _firestoreOverride = firestore,
       _fetcherOverride = fetcher,
       _venueByIdFetcherOverride = venueByIdFetcher;

  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  /// Fetches the latest venues directly from Firestore's server (never stale
  /// cache) with a 10-second timeout, sorted newest-first with alphabetical
  /// `name` fallback.
  Future<List<VenueModel>> fetchVenues() async {
    return _runWithErrorMapping(() async {
      final List<VenueModel> venues;
      if (_fetcherOverride != null) {
        venues = await _fetcherOverride().timeout(timeout);
      } else {
        final snapshot = await _firestore
            .collection('venues')
            .get(const GetOptions(source: Source.server))
            .timeout(timeout);
        venues = snapshot.docs
            .map((doc) => VenueModel.fromMap(doc.id, doc.data()))
            .toList();
      }
      return _sortVenues(venues);
    });
  }

  /// Fetches a single venue by [venueId] directly from Firestore's server
  /// with a 10-second timeout. Returns `null` if the document does not exist.
  Future<VenueModel?> fetchVenueById(String venueId) async {
    final trimmedId = venueId.trim();
    if (trimmedId.isEmpty) return null;
    return _runWithErrorMapping(() async {
      if (_venueByIdFetcherOverride != null) {
        return await _venueByIdFetcherOverride(trimmedId).timeout(timeout);
      }
      final doc = await _firestore
          .collection('venues')
          .doc(trimmedId)
          .get(const GetOptions(source: Source.server))
          .timeout(timeout);
      if (!doc.exists) return null;
      final data = doc.data();
      if (data == null) return null;
      return VenueModel.fromMap(doc.id, data);
    });
  }

  Future<T> _runWithErrorMapping<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on VenueFailure {
      rethrow;
    } on FirebaseException catch (e) {
      throw _mapFirebaseException(e);
    } on TimeoutException {
      throw const VenueFailure.network();
    } on SocketException {
      throw const VenueFailure.network();
    } catch (_) {
      throw const VenueFailure(
        code: 'unknown',
        message: 'An unexpected error occurred',
      );
    }
  }

  List<VenueModel> _sortVenues(List<VenueModel> venues) {
    final sorted = List<VenueModel>.from(venues);
    sorted.sort((a, b) {
      final aTime = a.updatedAt ?? a.createdAt;
      final bTime = b.updatedAt ?? b.createdAt;

      if (aTime != null && bTime != null) {
        final timeComparison = bTime.compareTo(aTime);
        if (timeComparison != 0) return timeComparison;
      } else if (aTime != null) {
        return -1;
      } else if (bTime != null) {
        return 1;
      }

      final nameComparison = a.name.toLowerCase().compareTo(
        b.name.toLowerCase(),
      );
      if (nameComparison != 0) return nameComparison;
      return a.id.compareTo(b.id);
    });
    return sorted;
  }

  VenueFailure _mapFirebaseException(FirebaseException e) {
    switch (e.code) {
      case 'unavailable':
      case 'deadline-exceeded':
      case 'network-request-failed':
        return const VenueFailure.network();
      case 'permission-denied':
        return const VenueFailure(
          code: 'permission-denied',
          message: 'You do not have permission to access venues',
        );
      case 'unauthenticated':
        return const VenueFailure(
          code: 'unauthenticated',
          message: 'Please sign in again',
        );
      default:
        return VenueFailure(
          code: e.code,
          message: 'Could not load venues. Please try again',
        );
    }
  }
}
