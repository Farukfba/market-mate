import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../models/location_model.dart';

/// Service for location operations
class LocationService {
  // ==================== PERMISSION HANDLING ====================

  /// Checks if location services are enabled
  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  /// Checks location permission status
  Future<LocationPermission> checkPermission() async {
    return await Geolocator.checkPermission();
  }

  /// Requests location permission
  Future<LocationPermission> requestPermission() async {
    return await Geolocator.requestPermission();
  }

  /// Ensures location permission is granted
  Future<bool> ensurePermission() async {
    // Check if location service is enabled
    final serviceEnabled = await isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception(
        'Location services are disabled. Please enable location services.',
      );
    }

    // Check permission
    LocationPermission permission = await checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Location permissions are permanently denied. Please enable them in settings.',
      );
    }

    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  // ==================== LOCATION RETRIEVAL ====================

  /// Gets current location
  Future<LocationModel> getCurrentLocation() async {
    await ensurePermission();

    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    // Get address from coordinates
    String? address;
    try {
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;
        address = _formatAddress(placemark);
      }
    } catch (e) {
      // Address lookup failed, continue without it
      address = null;
    }

    return LocationModel(
      latitude: position.latitude,
      longitude: position.longitude,
      address: address,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );
  }

  /// Gets last known location (faster, may be slightly outdated)
  Future<LocationModel?> getLastKnownLocation() async {
    await ensurePermission();

    final position = await Geolocator.getLastKnownPosition();
    if (position == null) return null;

    String? address;
    try {
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;
        address = _formatAddress(placemark);
      }
    } catch (e) {
      address = null;
    }

    return LocationModel(
      latitude: position.latitude,
      longitude: position.longitude,
      address: address,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );
  }

  /// Streams location updates
  Stream<LocationModel> streamLocationUpdates({
    int intervalMilliseconds = 5000,
    int distanceFilter = 10,
  }) {
    final locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: distanceFilter,
    );

    return Geolocator.getPositionStream(locationSettings: locationSettings)
        .asyncMap((position) async {
      String? address;
      try {
        final placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );

        if (placemarks.isNotEmpty) {
          final placemark = placemarks.first;
          address = _formatAddress(placemark);
        }
      } catch (e) {
        address = null;
      }

      return LocationModel(
        latitude: position.latitude,
        longitude: position.longitude,
        address: address,
        timestamp: DateTime.now().millisecondsSinceEpoch,
      );
    });
  }

  // ==================== GEOCODING ====================

  /// Gets location from address
  Future<LocationModel?> getLocationFromAddress(String address) async {
    try {
      final locations = await locationFromAddress(address);
      if (locations.isEmpty) return null;

      final location = locations.first;

      return LocationModel(
        latitude: location.latitude,
        longitude: location.longitude,
        address: address,
        timestamp: DateTime.now().millisecondsSinceEpoch,
      );
    } catch (e) {
      return null;
    }
  }

  /// Gets address from coordinates
  Future<String?> getAddressFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    try {
      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isEmpty) return null;

      return _formatAddress(placemarks.first);
    } catch (e) {
      return null;
    }
  }

  // ==================== DISTANCE CALCULATIONS ====================

  /// Calculates distance between two locations in meters
  double calculateDistance({
    required double startLatitude,
    required double startLongitude,
    required double endLatitude,
    required double endLongitude,
  }) {
    return Geolocator.distanceBetween(
      startLatitude,
      startLongitude,
      endLatitude,
      endLongitude,
    );
  }

  /// Calculates distance between two LocationModels in meters
  double calculateDistanceBetweenLocations(
    LocationModel start,
    LocationModel end,
  ) {
    return calculateDistance(
      startLatitude: start.latitude,
      startLongitude: start.longitude,
      endLatitude: end.latitude,
      endLongitude: end.longitude,
    );
  }

  /// Calculates distance in kilometers
  double calculateDistanceInKm({
    required double startLatitude,
    required double startLongitude,
    required double endLatitude,
    required double endLongitude,
  }) {
    final distanceInMeters = calculateDistance(
      startLatitude: startLatitude,
      startLongitude: startLongitude,
      endLatitude: endLatitude,
      endLongitude: endLongitude,
    );
    return distanceInMeters / 1000;
  }

  /// Calculates bearing between two locations (direction in degrees)
  double calculateBearing({
    required double startLatitude,
    required double startLongitude,
    required double endLatitude,
    required double endLongitude,
  }) {
    return Geolocator.bearingBetween(
      startLatitude,
      startLongitude,
      endLatitude,
      endLongitude,
    );
  }

  // ==================== UTILITY METHODS ====================

  /// Formats placemark to readable address
  String _formatAddress(Placemark placemark) {
    final parts = <String>[];

    if (placemark.street != null && placemark.street!.isNotEmpty) {
      parts.add(placemark.street!);
    }
    if (placemark.subLocality != null && placemark.subLocality!.isNotEmpty) {
      parts.add(placemark.subLocality!);
    }
    if (placemark.locality != null && placemark.locality!.isNotEmpty) {
      parts.add(placemark.locality!);
    }
    if (placemark.administrativeArea != null &&
        placemark.administrativeArea!.isNotEmpty) {
      parts.add(placemark.administrativeArea!);
    }
    if (placemark.country != null && placemark.country!.isNotEmpty) {
      parts.add(placemark.country!);
    }

    return parts.join(', ');
  }

  /// Formats distance for display
  String formatDistance(double distanceInMeters) {
    if (distanceInMeters < 1000) {
      return '${distanceInMeters.toStringAsFixed(0)} m';
    } else {
      final km = distanceInMeters / 1000;
      return '${km.toStringAsFixed(1)} km';
    }
  }

  /// Opens device location settings
  Future<bool> openLocationSettings() async {
    return await Geolocator.openLocationSettings();
  }

  /// Opens app settings
  Future<bool> openAppSettings() async {
    return await Geolocator.openAppSettings();
  }
}
