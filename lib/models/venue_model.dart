import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents an event hall or room stored in the Firestore `venues` collection.
class VenueModel {
  final String id;
  final String name;
  final String location;
  final int capacity;
  final String photoUrl;
  final String description;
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
    if (value is int) return value;
    if (value is num) return value.isFinite ? value.toInt() : 0;
    if (value is String) {
      final trimmed = value.trim();
      final parsedInt = int.tryParse(trimmed);
      if (parsedInt != null) return parsedInt;
      final parsedDouble = double.tryParse(trimmed);
      if (parsedDouble != null && parsedDouble.isFinite) {
        return parsedDouble.toInt();
      }
    }
    return 0;
  }

  static double _parsePricePerHour(dynamic value) {
    if (value is num) return value.isFinite ? value.toDouble() : 0.0;
    if (value is String) {
      final parsed = double.tryParse(value.trim());
      if (parsed != null && parsed.isFinite) return parsed;
    }
    return 0.0;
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
