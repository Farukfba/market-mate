import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/text_styles.dart';
import '../../data/models/request_model.dart';
import '../chat/chat_screen.dart';

class LiveTrackingScreen extends StatefulWidget {
  final RequestModel request;

  const LiveTrackingScreen({
    Key? key,
    required this.request,
  }) : super(key: key);

  @override
  State<LiveTrackingScreen> createState() => _LiveTrackingScreenState();
}

class _LiveTrackingScreenState extends State<LiveTrackingScreen> {
  GoogleMapController? _mapController;
  Position? _agentPosition;
  StreamSubscription<Position>? _positionSubscription;
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};

  @override
  void initState() {
    super.initState();
    _setupInitialMarkers();
    _startLocationTracking();
  }

  void _setupInitialMarkers() {
    _markers = {
      Marker(
        markerId: const MarkerId('pickup'),
        position: LatLng(
          widget.request.pickupLocation.latitude,
          widget.request.pickupLocation.longitude,
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: const InfoWindow(title: 'Pickup Location'),
      ),
      Marker(
        markerId: const MarkerId('dropoff'),
        position: LatLng(
          widget.request.dropoffLocation.latitude,
          widget.request.dropoffLocation.longitude,
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: const InfoWindow(title: 'Dropoff Location'),
      ),
    };
  }

  Future<void> _startLocationTracking() async {
    // Check permissions
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      print('⚠️ Location services are disabled.');
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        print('⚠️ Location permissions are denied');
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      print('⚠️ Location permissions are permanently denied');
      return;
    }

    // Start listening to location updates
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10, // Update every 10 meters
    );

    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen((Position position) {
      setState(() {
        _agentPosition = position;
        _updateAgentMarker(position);
        _updateRoute();
      });
    });
  }

  void _updateAgentMarker(Position position) {
    _markers.removeWhere((m) => m.markerId.value == 'agent');
    _markers.add(
      Marker(
        markerId: const MarkerId('agent'),
        position: LatLng(position.latitude, position.longitude),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        infoWindow: const InfoWindow(title: 'Agent Location'),
        rotation: position.heading,
      ),
    );
  }

  void _updateRoute() {
    if (_agentPosition == null) return;

    // Create polyline from agent to pickup or dropoff
    LatLng destination;
    Color polylineColor;

    if (widget.request.status == 'assigned') {
      // Agent going to pickup
      destination = LatLng(
        widget.request.pickupLocation.latitude,
        widget.request.pickupLocation.longitude,
      );
      polylineColor = AppColors.success;
    } else {
      // Agent going to dropoff
      destination = LatLng(
        widget.request.dropoffLocation.latitude,
        widget.request.dropoffLocation.longitude,
      );
      polylineColor = AppColors.primary;
    }

    _polylines = {
      Polyline(
        polylineId: const PolylineId('route'),
        points: [
          LatLng(_agentPosition!.latitude, _agentPosition!.longitude),
          destination,
        ],
        color: polylineColor,
        width: 5,
        patterns: [PatternItem.dash(20), PatternItem.gap(10)],
      ),
    };
  }

  double _calculateDistance(LatLng from, LatLng to) {
    return Geolocator.distanceBetween(
      from.latitude,
      from.longitude,
      to.latitude,
      to.longitude,
    );
  }

  String _formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.toStringAsFixed(0)} m';
    } else {
      return '${(meters / 1000).toStringAsFixed(1)} km';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Tracking'),
        backgroundColor: AppColors.primary,
      ),
      body: Stack(
        children: [
          // Map
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: LatLng(
                widget.request.pickupLocation.latitude,
                widget.request.pickupLocation.longitude,
              ),
              zoom: 14,
            ),
            markers: _markers,
            polylines: _polylines,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            zoomControlsEnabled: false,
            onMapCreated: (controller) {
              _mapController = controller;
            },
          ),

          // Status Card at bottom
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Card(
              elevation: 8,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.local_shipping,
                            color: AppColors.primary,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.request.status == 'assigned'
                                    ? 'Agent En Route to Pickup'
                                    : 'Delivering Your Item',
                                style: AppTextStyles.h3,
                              ),
                              const SizedBox(height: 4),
                              if (_agentPosition != null) ...[
                                Text(
                                  'Distance: ${_formatDistance(_calculateDistance(
                                    LatLng(_agentPosition!.latitude,
                                        _agentPosition!.longitude),
                                    widget.request.status == 'assigned'
                                        ? LatLng(
                                            widget.request.pickupLocation
                                                .latitude,
                                            widget.request.pickupLocation
                                                .longitude,
                                          )
                                        : LatLng(
                                            widget.request.dropoffLocation
                                                .latitude,
                                            widget.request.dropoffLocation
                                                .longitude,
                                          ),
                                  ))}',
                                  style: AppTextStyles.body2.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ] else
                                Text(
                                  'Waiting for location...',
                                  style: AppTextStyles.body2.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              // TODO: Implement call agent
                            },
                            icon: const Icon(Icons.phone),
                            label: const Text('Call Agent'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              final authState = context.read<AuthBloc>().state;
                              final currentUserId =
                                  authState is AuthAuthenticated
                                      ? authState.user.userId
                                      : '';
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ChatScreen(
                                    request: widget.request,
                                    currentUserId: currentUserId,
                                    currentUserRole: 'customer',
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.chat),
                            label: const Text('Chat'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Live indicator
          Positioned(
            top: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.error,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.error.withOpacity(0.3),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'LIVE',
                    style: AppTextStyles.caption.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _mapController?.dispose();
    super.dispose();
  }
}
