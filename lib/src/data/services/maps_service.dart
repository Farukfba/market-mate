import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/location_model.dart';
import 'dart:math' show cos, sqrt, asin;

/// Service for Google Maps operations
class MapsService {
  // ==================== MAP UTILITIES ====================

  /// Converts LocationModel to LatLng
  LatLng locationToLatLng(LocationModel location) {
    return LatLng(location.latitude, location.longitude);
  }

  /// Converts LatLng to LocationModel
  LocationModel latLngToLocation(LatLng latLng, {String? address}) {
    return LocationModel(
      latitude: latLng.latitude,
      longitude: latLng.longitude,
      address: address,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );
  }

  /// Creates a marker
  Marker createMarker({
    required String markerId,
    required LatLng position,
    String? title,
    String? snippet,
    BitmapDescriptor? icon,
    VoidCallback? onTap,
  }) {
    return Marker(
      markerId: MarkerId(markerId),
      position: position,
      infoWindow: InfoWindow(
        title: title,
        snippet: snippet,
      ),
      icon: icon ?? BitmapDescriptor.defaultMarker,
      onTap: onTap,
    );
  }

  /// Creates a polyline between two points
  Polyline createPolyline({
    required String polylineId,
    required List<LatLng> points,
    Color color = const Color(0xFF2196F3),
    int width = 5,
  }) {
    return Polyline(
      polylineId: PolylineId(polylineId),
      points: points,
      color: color,
      width: width,
      startCap: Cap.roundCap,
      endCap: Cap.roundCap,
      geodesic: true,
    );
  }

  /// Creates a circle
  Circle createCircle({
    required String circleId,
    required LatLng center,
    required double radius,
    Color fillColor = const Color(0x222196F3),
    Color strokeColor = const Color(0xFF2196F3),
    int strokeWidth = 2,
  }) {
    return Circle(
      circleId: CircleId(circleId),
      center: center,
      radius: radius,
      fillColor: fillColor,
      strokeColor: strokeColor,
      strokeWidth: strokeWidth,
    );
  }

  // ==================== CAMERA OPERATIONS ====================

  /// Creates camera position
  CameraPosition createCameraPosition({
    required LatLng target,
    double zoom = 14.0,
    double tilt = 0.0,
    double bearing = 0.0,
  }) {
    return CameraPosition(
      target: target,
      zoom: zoom,
      tilt: tilt,
      bearing: bearing,
    );
  }

  /// Animates camera to position
  Future<void> animateCamera(
    GoogleMapController controller,
    LatLng position, {
    double zoom = 14.0,
  }) async {
    await controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: position, zoom: zoom),
      ),
    );
  }

  /// Fits bounds to show multiple markers
  Future<void> fitBounds(
    GoogleMapController controller,
    List<LatLng> positions, {
    double padding = 100.0,
  }) async {
    if (positions.isEmpty) return;

    if (positions.length == 1) {
      await animateCamera(controller, positions.first);
      return;
    }

    final bounds = _calculateBounds(positions);
    await controller.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, padding),
    );
  }

  /// Calculates bounds from positions
  LatLngBounds _calculateBounds(List<LatLng> positions) {
    double south = positions.first.latitude;
    double north = positions.first.latitude;
    double west = positions.first.longitude;
    double east = positions.first.longitude;

    for (final position in positions) {
      if (position.latitude < south) south = position.latitude;
      if (position.latitude > north) north = position.latitude;
      if (position.longitude < west) west = position.longitude;
      if (position.longitude > east) east = position.longitude;
    }

    return LatLngBounds(
      southwest: LatLng(south, west),
      northeast: LatLng(north, east),
    );
  }

  // ==================== DISTANCE & ROUTE ====================

  /// Calculates straight-line distance between two points (Haversine formula)
  double calculateDistance(LatLng start, LatLng end) {
    const earthRadius = 6371000.0; // meters

    final lat1 = start.latitude * (3.141592653589793 / 180.0);
    final lat2 = end.latitude * (3.141592653589793 / 180.0);
    final dLat = (end.latitude - start.latitude) * (3.141592653589793 / 180.0);
    final dLon = (end.longitude - start.longitude) * (3.141592653589793 / 180.0);

    final a = (sin(dLat / 2) * sin(dLat / 2)) +
        (cos(lat1) * cos(lat2) * sin(dLon / 2) * sin(dLon / 2));

    final c = 2 * asin(sqrt(a));

    return earthRadius * c;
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

  /// Calculates estimated time based on distance (assuming 30 km/h average)
  Duration estimateTime(double distanceInMeters) {
    const averageSpeedKmh = 30.0;
    final distanceKm = distanceInMeters / 1000;
    final hours = distanceKm / averageSpeedKmh;
    final minutes = (hours * 60).round();
    return Duration(minutes: minutes);
  }

  /// Formats duration for display
  String formatDuration(Duration duration) {
    if (duration.inHours > 0) {
      final hours = duration.inHours;
      final minutes = duration.inMinutes.remainder(60);
      return '${hours}h ${minutes}m';
    } else {
      return '${duration.inMinutes}m';
    }
  }

  /// Creates a simple route polyline (straight line)
  List<LatLng> createSimpleRoute(LatLng start, LatLng end) {
    return [start, end];
  }

  /// Creates intermediate points between start and end
  List<LatLng> createIntermediatePoints(
    LatLng start,
    LatLng end, {
    int numberOfPoints = 10,
  }) {
    final points = <LatLng>[];
    points.add(start);

    for (int i = 1; i < numberOfPoints; i++) {
      final fraction = i / numberOfPoints;
      final lat = start.latitude + (end.latitude - start.latitude) * fraction;
      final lng = start.longitude + (end.longitude - start.longitude) * fraction;
      points.add(LatLng(lat, lng));
    }

    points.add(end);
    return points;
  }

  // ==================== MARKER CUSTOMIZATION ====================

  /// Creates a custom marker from asset
  Future<BitmapDescriptor> createMarkerFromAsset(
    String assetPath, {
    int width = 100,
  }) async {
    return await BitmapDescriptor.fromAssetImage(
      const ImageConfiguration(size: Size(48, 48)),
      assetPath,
    );
  }

  /// Creates colored marker
  BitmapDescriptor createColoredMarker(double hue) {
    return BitmapDescriptor.defaultMarkerWithHue(hue);
  }

  // ==================== MAP STYLE ====================

  /// Gets map style JSON (optional, for custom styling)
  String getMapStyleJson() {
    // Return empty string for default style
    // Can be customized with a JSON style from Google Maps Styling Wizard
    return '';
  }

  /// Sets map style
  Future<void> setMapStyle(
    GoogleMapController controller,
    String styleJson,
  ) async {
    await controller.setMapStyle(styleJson);
  }

  // ==================== UTILITY ====================

  /// Checks if location is within radius
  bool isWithinRadius(
    LatLng center,
    LatLng point,
    double radiusInMeters,
  ) {
    final distance = calculateDistance(center, point);
    return distance <= radiusInMeters;
  }

  /// Gets map type from string
  MapType getMapType(String type) {
    switch (type.toLowerCase()) {
      case 'normal':
        return MapType.normal;
      case 'satellite':
        return MapType.satellite;
      case 'terrain':
        return MapType.terrain;
      case 'hybrid':
        return MapType.hybrid;
      default:
        return MapType.normal;
    }
  }
}

/// Helper function for sine calculation
double sin(double radians) {
  return radians - (radians * radians * radians) / 6 + (radians * radians * radians * radians * radians) / 120;
}
