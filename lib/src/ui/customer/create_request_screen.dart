import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/request/request_bloc.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/text_styles.dart';
import '../../data/models/location_model.dart';
import '../../data/service_locator.dart';

class CreateRequestScreen extends StatefulWidget {
  const CreateRequestScreen({Key? key}) : super(key: key);

  @override
  State<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends State<CreateRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _itemDescriptionController = TextEditingController();

  LocationModel? _pickupLocation;
  LocationModel? _dropoffLocation;
  GoogleMapController? _mapController;

  final LatLng _initialPosition =
      const LatLng(6.5244, 3.3792); // Lagos, Nigeria
  Set<Marker> _markers = {};

  bool _isSelectingPickup = true;

  @override
  void dispose() {
    _itemDescriptionController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  void _onMapTapped(LatLng position) {
    setState(() {
      if (_isSelectingPickup) {
        _pickupLocation = LocationModel(
          latitude: position.latitude,
          longitude: position.longitude,
          address: 'Pickup Location', // TODO: Reverse geocode
        );
        _updateMarkers();
      } else {
        _dropoffLocation = LocationModel(
          latitude: position.latitude,
          longitude: position.longitude,
          address: 'Dropoff Location', // TODO: Reverse geocode
        );
        _updateMarkers();
      }
    });
  }

  void _updateMarkers() {
    _markers.clear();

    if (_pickupLocation != null) {
      _markers.add(
        Marker(
          markerId: const MarkerId('pickup'),
          position:
              LatLng(_pickupLocation!.latitude, _pickupLocation!.longitude),
          icon:
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          infoWindow: const InfoWindow(title: 'Pickup Location'),
        ),
      );
    }

    if (_dropoffLocation != null) {
      _markers.add(
        Marker(
          markerId: const MarkerId('dropoff'),
          position:
              LatLng(_dropoffLocation!.latitude, _dropoffLocation!.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: const InfoWindow(title: 'Dropoff Location'),
        ),
      );
    }
  }

  void _submitRequest(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      if (_pickupLocation == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select a pickup location'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      if (_dropoffLocation == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select a dropoff location'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      // Get customer ID from auth state
      final authState = context.read<AuthBloc>().state;
      if (authState is! AuthAuthenticated) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please log in to create a request'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      print(
          '🔵 [CreateRequest] Creating request for user: ${authState.user.userId}');
      context.read<RequestBloc>().add(
            RequestCreate(
              customerId: authState.user.userId,
              pickupLocation: _pickupLocation!,
              dropoffLocation: _dropoffLocation!,
              itemDescription: _itemDescriptionController.text.trim(),
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Request'),
      ),
      body: BlocProvider(
        create: (context) => RequestBloc(
          requestRepository: ServiceLocator().requestRepository,
        ),
        child: BlocConsumer<RequestBloc, RequestState>(
          listener: (context, state) {
            if (state is RequestError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.error,
                ),
              );
            } else if (state is RequestCreated) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Request created successfully!'),
                  backgroundColor: AppColors.success,
                ),
              );
              Navigator.pop(context);
            }
          },
          builder: (context, state) {
            final isLoading = state is RequestLoading;

            return Column(
              children: [
                // Map Section
                Expanded(
                  flex: 3,
                  child: Stack(
                    children: [
                      GoogleMap(
                        onMapCreated: _onMapCreated,
                        initialCameraPosition: CameraPosition(
                          target: _initialPosition,
                          zoom: 12,
                        ),
                        markers: _markers,
                        onTap: _onMapTapped,
                        myLocationEnabled: true,
                        myLocationButtonEnabled: true,
                        zoomControlsEnabled: false,
                      ),

                      // Location Type Selector
                      Positioned(
                        top: 16,
                        left: 16,
                        right: 16,
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _LocationTypeButton(
                                    icon: Icons.location_on,
                                    label: 'Pickup',
                                    isSelected: _isSelectingPickup,
                                    hasLocation: _pickupLocation != null,
                                    onTap: () {
                                      setState(() {
                                        _isSelectingPickup = true;
                                      });
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _LocationTypeButton(
                                    icon: Icons.place,
                                    label: 'Dropoff',
                                    isSelected: !_isSelectingPickup,
                                    hasLocation: _dropoffLocation != null,
                                    onTap: () {
                                      setState(() {
                                        _isSelectingPickup = false;
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Instruction
                      Positioned(
                        bottom: 16,
                        left: 16,
                        right: 16,
                        child: Card(
                          color: AppColors.primary,
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.touch_app,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _isSelectingPickup
                                        ? 'Tap on the map to set pickup location'
                                        : 'Tap on the map to set dropoff location',
                                    style: AppTextStyles.body2.copyWith(
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Form Section
                Expanded(
                  flex: 2,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Request Details',
                            style: AppTextStyles.h3,
                          ),
                          const SizedBox(height: 16),

                          // Item Description
                          TextFormField(
                            controller: _itemDescriptionController,
                            decoration: const InputDecoration(
                              labelText: 'What needs to be delivered?',
                              hintText: 'e.g., Documents, Food, Medicine',
                              prefixIcon: Icon(Icons.description_outlined),
                            ),
                            maxLines: 3,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please describe the item';
                              }
                              return null;
                            },
                            enabled: !isLoading,
                          ),

                          const SizedBox(height: 24),

                          // Location Summary
                          if (_pickupLocation != null ||
                              _dropoffLocation != null) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (_pickupLocation != null) ...[
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.location_on,
                                          color: AppColors.success,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'Pickup: ${_pickupLocation!.address}',
                                            style: AppTextStyles.body2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                  if (_pickupLocation != null &&
                                      _dropoffLocation != null)
                                    const SizedBox(height: 8),
                                  if (_dropoffLocation != null) ...[
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.place,
                                          color: AppColors.error,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'Dropoff: ${_dropoffLocation!.address}',
                                            style: AppTextStyles.body2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],

                          // Submit Button
                          ElevatedButton(
                            onPressed: isLoading
                                ? null
                                : () => _submitRequest(context),
                            child: isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : const Text('Create Request'),
                          ),
                        ],
                      ),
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
}

// Location Type Button Widget
class _LocationTypeButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final bool hasLocation;
  final VoidCallback onTap;

  const _LocationTypeButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.hasLocation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : hasLocation
                  ? AppColors.success.withOpacity(0.1)
                  : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : hasLocation
                    ? AppColors.success
                    : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              hasLocation ? Icons.check_circle : icon,
              color: isSelected
                  ? Colors.white
                  : hasLocation
                      ? AppColors.success
                      : AppColors.textSecondary,
              size: 20,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: AppTextStyles.body2.copyWith(
                color: isSelected
                    ? Colors.white
                    : hasLocation
                        ? AppColors.success
                        : AppColors.textPrimary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
