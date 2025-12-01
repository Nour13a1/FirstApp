import 'package:google_maps_flutter/google_maps_flutter.dart';

class SavedLocation {
  final String id;
  final String name;
  final LatLng position;
  final String address;
  final DateTime createdAt;

  SavedLocation({
    required this.id,
    required this.name,
    required this.position,
    this.address = '',
    required this.createdAt,
  });

  // Convert to Map for saving to database/shared preferences
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'latitude': position.latitude,
      'longitude': position.longitude,
      'address': address,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Create from Map (from shared preferences)
  factory SavedLocation.fromMap(Map<String, dynamic> map) {
    return SavedLocation(
      id: map['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: map['name'] ?? 'Unnamed Location',
      position: LatLng(
        (map['latitude'] as num).toDouble(),
        (map['longitude'] as num).toDouble(),
      ),
      address: map['address'] ?? '',
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'])
          : DateTime.now(),
    );
  }
}