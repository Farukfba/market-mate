import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:market_mate/src/blocs/request/request_bloc.dart';
import 'package:market_mate/src/data/models/request_model.dart';
import 'package:market_mate/src/data/services/maps_service.dart';
import 'package:market_mate/src/core/constants/colors.dart';
import 'package:market_mate/src/data/service_locator.dart';

class TrackDeliveryScreen extends StatefulWidget {
  final String requestId;

  const TrackDeliveryScreen({
    super.key,
    required this.requestId,
  });

  @override
  State<TrackDeliveryScreen> createState() => _TrackDeliveryScreenState();
}

class _TrackDeliveryScreenState extends State<TrackDeliveryScreen> {
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};
  Timer? _locationUpdateTimer;
  
  final MapsService _mapsService = ServiceLocator().mapsService;

  RequestModel? _currentRequest;
  LatLng? _agentLocation;

  @override
  void initState() {
    super.initState();
    _loadRequestDetails();
    _startLocationUpdates();
  }

  @override
  void dispose() {
    _locationUpdateTimer?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  void _loadRequestDetails() {
    context.read<RequestBloc>().add(RequestLoad(widget.requestId));
  }

  void _startLocationUpdates() {
    // Update agent location every 30 seconds
    _locationUpdateTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _loadRequestDetails(),
    );
  }

  void _updateMapMarkers() {
    if (_currentRequest == null) return;

    _markers.clear();

    // Pickup marker
    _markers.add(
      Marker(
        markerId: const MarkerId('pickup'),
        position: LatLng(
          _currentRequest!.pickupLocation.latitude,
          _currentRequest!.pickupLocation.longitude,
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: InfoWindow(
          title: 'Pickup Location',
          snippet: _currentRequest!.pickupLocation.address ?? '',
        ),
      ),
    );

    // Dropoff marker
    _markers.add(
      Marker(
        markerId: const MarkerId('dropoff'),
        position: LatLng(
          _currentRequest!.dropoffLocation.latitude,
          _currentRequest!.dropoffLocation.longitude,
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: InfoWindow(
          title: 'Dropoff Location',
          snippet: _currentRequest!.dropoffLocation.address ?? '',
        ),
      ),
    );

    // Agent marker (if available)
    if (_agentLocation != null) {
      _markers.add(
        Marker(
          markerId: const MarkerId('agent'),
          position: _agentLocation!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: const InfoWindow(
            title: 'Agent Location',
            snippet: 'Current position',
          ),
        ),
      );

      // Draw route from agent to next destination
      _updateRoute();
    }

    setState(() {});
  }

  void _updateRoute() {
    if (_agentLocation == null || _currentRequest == null) return;

    _polylines.clear();

    // Determine next destination based on status
    LatLng destination;
    if (_currentRequest!.status == 'accepted' ||
        _currentRequest!.status == 'in_progress') {
      // Agent heading to pickup
      destination = LatLng(
        _currentRequest!.pickupLocation.latitude,
        _currentRequest!.pickupLocation.longitude,
      );
    } else {
      // Agent heading to dropoff
      destination = LatLng(
        _currentRequest!.dropoffLocation.latitude,
        _currentRequest!.dropoffLocation.longitude,
      );
    }

    // Create polyline from agent to destination
    _polylines.add(
      _mapsService.createPolyline(
        polylineId: 'agent_route',
        points: [_agentLocation!, destination],
        color: AppColors.primary,
        width: 4,
      ),
    );

    // Also show full route from pickup to dropoff
    _polylines.add(
      _mapsService.createPolyline(
        polylineId: 'full_route',
        points: [
          LatLng(
            _currentRequest!.pickupLocation.latitude,
            _currentRequest!.pickupLocation.longitude,
          ),
          LatLng(
            _currentRequest!.dropoffLocation.latitude,
            _currentRequest!.dropoffLocation.longitude,
          ),
        ],
        color: AppColors.grey400,
        width: 3,
      ),
    );

    setState(() {});
  }

  void _fitMapToShowAllMarkers() {
    if (_markers.isEmpty || _mapController == null) return;

    final positions = _markers.map((m) => m.position).toList();
    if (_agentLocation != null) positions.add(_agentLocation!);

    if (positions.isEmpty) return;

    double minLat = positions.first.latitude;
    double maxLat = positions.first.latitude;
    double minLng = positions.first.longitude;
    double maxLng = positions.first.longitude;

    for (final pos in positions) {
      if (pos.latitude < minLat) minLat = pos.latitude;
      if (pos.latitude > maxLat) maxLat = pos.latitude;
      if (pos.longitude < minLng) minLng = pos.longitude;
      if (pos.longitude > maxLng) maxLng = pos.longitude;
    }

    final bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );

    _mapController?.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 100),
    );
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'pending':
        return 'Finding Agent...';
      case 'accepted':
        return 'Agent Assigned';
      case 'in_progress':
        return 'Heading to Pickup';
      case 'picked_up':
        return 'Item Picked Up';
      case 'delivering':
        return 'On The Way';
      case 'delivered':
        return 'Delivered';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return AppColors.warning;
      case 'accepted':
      case 'in_progress':
        return AppColors.info;
      case 'picked_up':
      case 'delivering':
        return AppColors.primary;
      case 'delivered':
      case 'completed':
        return AppColors.success;
      case 'cancelled':
        return AppColors.error;
      default:
        return AppColors.grey500;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.hourglass_empty;
      case 'accepted':
        return Icons.person_pin_circle;
      case 'in_progress':
        return Icons.directions_run;
      case 'picked_up':
        return Icons.inventory_2;
      case 'delivering':
        return Icons.local_shipping;
      case 'delivered':
        return Icons.check_circle;
      case 'completed':
        return Icons.done_all;
      case 'cancelled':
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Track Delivery'),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline),
            onPressed: () {
              if (_currentRequest?.assignedAgentId != null) {
                Navigator.pushNamed(
                  context,
                  '/customer/chat',
                  arguments: {
                    'requestId': widget.requestId,
                    'agentId': _currentRequest!.assignedAgentId,
                  },
                );
              }
            },
            tooltip: 'Chat with Agent',
          ),
        ],
      ),
      body: BlocListener<RequestBloc, RequestState>(
        listener: (context, state) {
          if (state is RequestLoaded) {
            setState(() {
              _currentRequest = state.request;
              // TODO: Load task to get agent location
              // For now, we'll use a placeholder
              _updateMapMarkers();
              _fitMapToShowAllMarkers();
            });
          } else if (state is RequestError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        child: BlocBuilder<RequestBloc, RequestState>(
          builder: (context, state) {
            if (state is RequestLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (_currentRequest == null) {
              return const Center(
                child: Text('Loading delivery details...'),
              );
            }

            return Column(
              children: [
                // Status header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _getStatusColor(_currentRequest!.status),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Row(
                      children: [
                        Icon(
                          _getStatusIcon(_currentRequest!.status),
                          color: Colors.white,
                          size: 32,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _getStatusText(_currentRequest!.status),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Request #${widget.requestId.substring(0, 8)}',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Map
                Expanded(
                  flex: 3,
                  child: GoogleMap(
                    onMapCreated: (controller) {
                      _mapController = controller;
                      _fitMapToShowAllMarkers();
                    },
                    initialCameraPosition: CameraPosition(
                      target: LatLng(
                        _currentRequest!.pickupLocation.latitude,
                        _currentRequest!.pickupLocation.longitude,
                      ),
                      zoom: 14,
                    ),
                    markers: _markers,
                    polylines: _polylines,
                    myLocationEnabled: true,
                    myLocationButtonEnabled: true,
                    mapToolbarEnabled: false,
                  ),
                ),

                // Delivery details
                Expanded(
                  flex: 2,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        // Timeline
                        _buildTimeline(),

                        const SizedBox(height: 24),

                        // Item details
                        _buildDetailCard(
                          icon: Icons.inventory_2_outlined,
                          title: 'Item Description',
                          content: _currentRequest!.itemDescription,
                        ),

                        const SizedBox(height: 16),

                        // Fee
                        _buildDetailCard(
                          icon: Icons.payment,
                          title: 'Delivery Fee',
                          content: '₦${_currentRequest!.estimatedFee.toStringAsFixed(2)}',
                          contentStyle: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Action buttons
                        if (_currentRequest!.status != 'completed' &&
                            _currentRequest!.status != 'cancelled')
                          Row(
                            children: [
                              if (_currentRequest!.assignedAgentId != null)
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      Navigator.pushNamed(
                                        context,
                                        '/customer/chat',
                                        arguments: {
                                          'requestId': widget.requestId,
                                          'agentId': _currentRequest!.assignedAgentId,
                                        },
                                      );
                                    },
                                    icon: const Icon(Icons.chat),
                                    label: const Text('Chat'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColors.primary,
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                    ),
                                  ),
                                ),
                              if (_currentRequest!.assignedAgentId != null)
                                const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    _showCancelDialog();
                                  },
                                  icon: const Icon(Icons.cancel),
                                  label: const Text('Cancel'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.error,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                  ),
                                ),
                              ),
                            ],
                          ),

                        if (_currentRequest!.status == 'delivered')
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pushNamed(
                                context,
                                '/customer/rate-agent',
                                arguments: {
                                  'requestId': widget.requestId,
                                  'agentId': _currentRequest!.assignedAgentId,
                                },
                              );
                            },
                            icon: const Icon(Icons.star),
                            label: const Text('Rate Agent'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTimeline() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTimelineItem(
          icon: Icons.location_on,
          title: 'Pickup',
          subtitle: _currentRequest!.pickupLocation.address ?? '',
          isActive: true,
          isCompleted: _currentRequest!.status != 'pending' &&
              _currentRequest!.status != 'accepted',
        ),
        _buildTimelineDivider(),
        _buildTimelineItem(
          icon: Icons.flag,
          title: 'Dropoff',
          subtitle: _currentRequest!.dropoffLocation.address ?? '',
          isActive: _currentRequest!.status == 'delivering' ||
              _currentRequest!.status == 'delivered',
          isCompleted: _currentRequest!.status == 'delivered' ||
              _currentRequest!.status == 'completed',
        ),
      ],
    );
  }

  Widget _buildTimelineItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isActive,
    required bool isCompleted,
  }) {
    final color = isCompleted
        ? AppColors.success
        : isActive
            ? AppColors.primary
            : AppColors.grey400;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: Icon(
            isCompleted ? Icons.check : icon,
            color: color,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimelineDivider() {
    return Container(
      margin: const EdgeInsets.only(left: 19, top: 4, bottom: 4),
      width: 2,
      height: 20,
      color: AppColors.grey300,
    );
  }

  Widget _buildDetailCard({
    required IconData icon,
    required String title,
    required String content,
    TextStyle? contentStyle,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  content,
                  style: contentStyle ??
                      const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showCancelDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Request'),
        content: const Text(
          'Are you sure you want to cancel this delivery request? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No, Keep It'),
          ),
          TextButton(
            onPressed: () {
              context.read<RequestBloc>().add(
                    RequestCancel(widget.requestId),
                  );
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Return to home
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Request cancelled'),
                  backgroundColor: AppColors.error,
                ),
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.error,
            ),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }
}
