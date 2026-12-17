import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents an event hall or room stored in the Firestore `venues` collection.
class VenueModel {
  final String id;
  final String name;
  final String location;
  final int capacity;
  final String photoUrl;
  final String description;

  /// Hourly rental rate; `0.0` is the default fallback when price is missing
  /// or invalid and must not be displayed to users as "Free".
  final double pricePerHour;
  final List<String> amenities;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const VenueModel({
    required this.id,
    required this.name,
    required this.location,
    required this.capacity,
    this.photoUrl = '',
    this.description = '',
    this.pricePerHour = 0.0,
    this.amenities = const [],
    this.createdAt,
    this.updatedAt,
  });

  /// Safely builds a [VenueModel] from a Firestore document [id] and [map].
  factory VenueModel.fromMap(String id, Map<String, dynamic> map) {
    return VenueModel(
      id: id,
      name: _parseString(map['name']),
      location: _parseString(map['location']),
      capacity: _parseCapacity(map['capacity']),
      photoUrl: _parseString(map['photoUrl']),
      description: _parseString(map['description']),
      pricePerHour: _parsePricePerHour(map['pricePerHour']),
      amenities: _parseAmenities(map['amenities']),
      createdAt: _parseDateTime(map['createdAt']),
      updatedAt: _parseDateTime(map['updatedAt']),
    );
  }

  /// Serializes this venue to a Firestore-compatible map.
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'location': location,
      'capacity': capacity,
      'photoUrl': photoUrl,
      'description': description,
      'pricePerHour': pricePerHour,
      'amenities': List<String>.from(amenities),
      if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
      if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
    };
  }

  static String _parseString(dynamic value) {
    if (value is String) return value.trim();
    return '';
  }

  static int _parseCapacity(dynamic value) {
    if (value == null) return 0;
    final num? parsed = value is num
        ? value
        : (value is String ? num.tryParse(value.trim()) : null);
    if (parsed == null || !parsed.isFinite || parsed <= 0 || parsed % 1 != 0) {
      return 0;
    }
    return parsed.toInt();
  }

  /// Parses `pricePerHour`, returning `0.0` when missing, invalid, non-finite,
  /// or negative. `0.0` is a fallback sentinel and must not be shown as "Free".
  static double _parsePricePerHour(dynamic value) {
    if (value == null) return 0.0;
    final double? parsed = value is num
        ? value.toDouble()
        : (value is String ? double.tryParse(value.trim()) : null);
    if (parsed == null || !parsed.isFinite || parsed < 0) return 0.0;
    return parsed == 0 ? 0.0 : parsed;
  }

  static List<String> _parseAmenities(dynamic value) {
    if (value is! List) return const [];
    final cleaned = <String>[];
    for (final item in value) {
      if (item is String) {
        final trimmed = item.trim();
        if (trimmed.isNotEmpty) cleaned.add(trimmed);
      }
    }
    return cleaned.isEmpty ? const [] : List<String>.unmodifiable(cleaned);
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value.trim());
    return null;
  }
}
