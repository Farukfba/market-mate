import 'package:equatable/equatable.dart';

/// Represents a geographic location with latitude and longitude
class LocationModel extends Equatable {
  final double latitude;
  final double longitude;
  final String? address;
  final int? timestamp;

  const LocationModel({
    required this.latitude,
    required this.longitude,
    this.address,
    this.timestamp,
  });

  /// Creates a LocationModel from JSON
  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      latitude: (json['lat'] ?? json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['lng'] ?? json['longitude'] ?? 0.0).toDouble(),
      address: json['address'] as String?,
      timestamp: json['timestamp'] as int?,
    );
  }

  /// Converts LocationModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'lat': latitude,
      'lng': longitude,
      if (address != null) 'address': address,
      if (timestamp != null) 'timestamp': timestamp,
    };
  }

  /// Creates a copy of this LocationModel with optional new values
  LocationModel copyWith({
    double? latitude,
    double? longitude,
    String? address,
    int? timestamp,
  }) {
    return LocationModel(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  List<Object?> get props => [latitude, longitude, address, timestamp];

  @override
  String toString() {
    return 'LocationModel(lat: $latitude, lng: $longitude, address: $address, timestamp: $timestamp)';
  }
}
