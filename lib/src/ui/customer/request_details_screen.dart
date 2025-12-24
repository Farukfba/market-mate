import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/request/request_bloc.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/text_styles.dart';
import '../../data/models/request_model.dart';
import '../../data/service_locator.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../tracking/live_tracking_screen.dart';
import '../chat/chat_screen.dart';
import '../rating/rating_screen.dart';

class RequestDetailsScreen extends StatefulWidget {
  final RequestModel request;

  const RequestDetailsScreen({
    Key? key,
    required this.request,
  }) : super(key: key);

  @override
  State<RequestDetailsScreen> createState() => _RequestDetailsScreenState();
}

class _RequestDetailsScreenState extends State<RequestDetailsScreen> {
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  RequestModel? _currentRequest;

  @override
  void initState() {
    super.initState();
    _currentRequest = widget.request;
    _setupMarkers();
  }

  void _setupMarkers() {
    final request = _currentRequest ?? widget.request;
    _markers = {
      Marker(
        markerId: const MarkerId('pickup'),
        position: LatLng(
          request.pickupLocation.latitude,
          request.pickupLocation.longitude,
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: InfoWindow(
          title: 'Pickup',
          snippet: request.pickupLocation.address ?? 'Pickup location',
        ),
      ),
      Marker(
        markerId: const MarkerId('dropoff'),
        position: LatLng(
          request.dropoffLocation.latitude,
          request.dropoffLocation.longitude,
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: InfoWindow(
          title: 'Dropoff',
          snippet: request.dropoffLocation.address ?? 'Dropoff location',
        ),
      ),
    };
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return AppColors.warning;
      case 'assigned':
        return AppColors.info;
      case 'in_progress':
        return AppColors.primary;
      case 'completed':
        return AppColors.success;
      case 'cancelled':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.access_time;
      case 'assigned':
        return Icons.person_pin;
      case 'in_progress':
        return Icons.local_shipping;
      case 'completed':
        return Icons.check_circle;
      case 'cancelled':
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'pending':
        return 'Finding Agent';
      case 'assigned':
        return 'Agent Assigned';
      case 'in_progress':
        return 'In Progress';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status;
    }
  }

  void _showCancelDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel Request'),
        content: const Text(
          'Are you sure you want to cancel this request? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<RequestBloc>().add(
                    RequestCancel(widget.request.requestId),
                  );
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    final currentUserId =
        authState is AuthAuthenticated ? authState.user.userId : '';

    return StreamBuilder<RequestModel?>(
      stream: ServiceLocator()
          .requestRepository
          .streamRequest(widget.request.requestId),
      initialData: widget.request,
      builder: (context, snapshot) {
        final request = snapshot.data ?? widget.request;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Request Details'),
            actions: [
              if (request.status == 'assigned' ||
                  request.status == 'in_progress')
                IconButton(
                  icon: const Icon(Icons.chat),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatScreen(
                          request: request,
                          currentUserId: currentUserId,
                          currentUserRole: 'customer',
                        ),
                      ),
                    );
                  },
                  tooltip: 'Chat',
                ),
              if (request.status == 'assigned' ||
                  request.status == 'in_progress')
                IconButton(
                  icon: const Icon(Icons.navigation),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            LiveTrackingScreen(request: request),
                      ),
                    );
                  },
                  tooltip: 'Live Tracking',
                ),
              if (request.status == 'pending' || request.status == 'assigned')
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: _showCancelDialog,
                  tooltip: 'Cancel Request',
                ),
            ],
          ),
          body: Column(
            children: [
              // Map Section
              SizedBox(
                height: 250,
                child: GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: LatLng(
                      request.pickupLocation.latitude,
                      request.pickupLocation.longitude,
                    ),
                    zoom: 13,
                  ),
                  markers: _markers,
                  onMapCreated: (controller) {
                    _mapController = controller;

                    // Animate to show both markers
                    Future.delayed(const Duration(milliseconds: 500), () {
                      if (_mapController != null) {
                        _mapController!.animateCamera(
                          CameraUpdate.newLatLngBounds(
                            LatLngBounds(
                              southwest: LatLng(
                                request.pickupLocation.latitude <
                                        request.dropoffLocation.latitude
                                    ? request.pickupLocation.latitude
                                    : request.dropoffLocation.latitude,
                                request.pickupLocation.longitude <
                                        request.dropoffLocation.longitude
                                    ? request.pickupLocation.longitude
                                    : request.dropoffLocation.longitude,
                              ),
                              northeast: LatLng(
                                request.pickupLocation.latitude >
                                        request.dropoffLocation.latitude
                                    ? request.pickupLocation.latitude
                                    : request.dropoffLocation.latitude,
                                request.pickupLocation.longitude >
                                        request.dropoffLocation.longitude
                                    ? request.pickupLocation.longitude
                                    : request.dropoffLocation.longitude,
                              ),
                            ),
                            100,
                          ),
                        );
                      }
                    });
                  },
                ),
              ),

              // Details Section
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Status Banner
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _getStatusColor(request.status)
                                .withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _getStatusColor(request.status)
                                  .withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _getStatusIcon(request.status),
                                color: _getStatusColor(request.status),
                                size: 32,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _getStatusText(request.status),
                                      style: AppTextStyles.h3.copyWith(
                                        color: _getStatusColor(request.status),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      timeago.format(
                                        DateTime.fromMillisecondsSinceEpoch(
                                          request.createdAt,
                                        ),
                                      ),
                                      style: AppTextStyles.caption.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Locations
                        Text('Trip Details', style: AppTextStyles.h3),
                        const SizedBox(height: 16),

                        _LocationTile(
                          icon: Icons.circle,
                          iconColor: Colors.green,
                          title: 'Pickup Location',
                          subtitle: request.pickupLocation.address ??
                              'No address available',
                        ),

                        const SizedBox(height: 8),

                        _LocationTile(
                          icon: Icons.location_on,
                          iconColor: Colors.red,
                          title: 'Dropoff Location',
                          subtitle: request.dropoffLocation.address ??
                              'No address available',
                        ),

                        const SizedBox(height: 24),

                        // Item Details
                        if (request.itemDescription.isNotEmpty) ...[
                          Text('Item Details', style: AppTextStyles.h3),
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Description',
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  request.itemDescription,
                                  style: AppTextStyles.body1,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],

                        // Price Details
                        Text('Payment Details', style: AppTextStyles.h3),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Delivery Fee',
                                    style: AppTextStyles.body1,
                                  ),
                                  Text(
                                    '₦${request.estimatedFee.toStringAsFixed(2)}',
                                    style: AppTextStyles.h3.copyWith(
                                      color: AppColors.success,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Agent Info (if assigned)
                        if (request.assignedAgentId != null) ...[
                          Text('Agent Information', style: AppTextStyles.h3),
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 30,
                                  backgroundColor:
                                      AppColors.primary.withOpacity(0.1),
                                  child: const Icon(
                                    Icons.person,
                                    size: 32,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Agent Assigned',
                                        style: AppTextStyles.body1.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'ID: ${request.assignedAgentId!.substring(0, 8)}',
                                        style: AppTextStyles.caption.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    // TODO: Call agent
                                  },
                                  icon: const Icon(Icons.phone),
                                  color: AppColors.primary,
                                ),
                              ],
                            ),
                          ),
                        ],

                        // Rating Button for Completed Requests
                        if (request.status == 'completed') ...[
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => RatingScreen(
                                      request: request,
                                      customerId: currentUserId,
                                    ),
                                  ),
                                );
                                if (result == true && mounted) {
                                  // Rating submitted, maybe refresh or go back
                                  Navigator.pop(context);
                                }
                              },
                              icon: const Icon(Icons.star),
                              label: const Text('Rate This Delivery'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                padding: const EdgeInsets.all(16),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LocationTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;

  const _LocationTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppTextStyles.body2,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
