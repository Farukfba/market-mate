import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:market_mate/src/blocs/request/request_bloc.dart';
import 'package:market_mate/src/blocs/auth/auth_bloc.dart';
import 'package:market_mate/src/data/models/location_model.dart';
import 'package:market_mate/src/data/services/location_service.dart';
import 'package:market_mate/src/data/services/maps_service.dart';
import 'package:market_mate/src/core/constants/colors.dart';
import 'package:market_mate/src/data/service_locator.dart';

class CreateRequestScreen extends StatefulWidget {
  const CreateRequestScreen({super.key});

  @override
  State<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends State<CreateRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _itemDescriptionController = TextEditingController();
  final _notesController = TextEditingController();
  
  GoogleMapController? _mapController;
  LocationModel? _pickupLocation;
  LocationModel? _dropoffLocation;
  bool _isSelectingPickup = true;
  LatLng? _currentPosition;
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  double? _estimatedDistance;
  double? _estimatedFee;
  bool _isLoadingLocation = true;

  final LocationService _locationService = ServiceLocator().locationService;
  final MapsService _mapsService = ServiceLocator().mapsService;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _itemDescriptionController.dispose();
    _notesController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    try {
      final position = await _locationService.getCurrentLocation();

      if (!mounted) return;
      
      setState(() {
        _currentPosition = LatLng(position.latitude, position.longitude);
        _isLoadingLocation = false;
      });

      _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: _currentPosition!,
            zoom: 15,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      
      setState(() {
        _isLoadingLocation = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to get location: $e')),
        );
      }
    }
  }

  Future<String?> _getAddressFromLatLng(double lat, double lng) async {
    try {
      return await _locationService.getAddressFromCoordinates(lat, lng);
    } catch (e) {
      return 'Unknown location';
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    if (_currentPosition != null) {
      controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: _currentPosition!,
            zoom: 15,
          ),
        ),
      );
    }
  }

  Future<void> _onMapTap(LatLng position) async {
    final address = await _getAddressFromLatLng(
      position.latitude,
      position.longitude,
    );

    final location = LocationModel(
      latitude: position.latitude,
      longitude: position.longitude,
      address: address,
    );

    if (!mounted) return;

    setState(() {
      if (_isSelectingPickup) {
        _pickupLocation = location;
        _markers.removeWhere((m) => m.markerId.value == 'pickup');
        _markers.add(
          Marker(
            markerId: const MarkerId('pickup'),
            position: position,
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
            infoWindow: InfoWindow(
              title: 'Pickup Location',
              snippet: address ?? 'Selected location',
            ),
          ),
        );
      } else {
        _dropoffLocation = location;
        _markers.removeWhere((m) => m.markerId.value == 'dropoff');
        _markers.add(
          Marker(
            markerId: const MarkerId('dropoff'),
            position: position,
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
            infoWindow: InfoWindow(
              title: 'Dropoff Location',
              snippet: address ?? 'Selected location',
            ),
          ),
        );
      }
    });

    // Calculate route if both locations are set
    if (_pickupLocation != null && _dropoffLocation != null) {
      await _calculateRoute();
    }
  }

  Future<void> _calculateRoute() async {
    if (_pickupLocation == null || _dropoffLocation == null) return;

    try {
      final distance = _locationService.calculateDistanceInKm(
        startLatitude: _pickupLocation!.latitude,
        startLongitude: _pickupLocation!.longitude,
        endLatitude: _dropoffLocation!.latitude,
        endLongitude: _dropoffLocation!.longitude,
      );

      // Simple fee calculation: ₦200 base + ₦100 per km
      final fee = 200.0 + (distance * 100.0);

      if (!mounted) return;

      setState(() {
        _estimatedDistance = distance;
        _estimatedFee = fee;
      });

      // Draw route on map (simple straight line for now)
      final polylinePoints = [
        LatLng(_pickupLocation!.latitude, _pickupLocation!.longitude),
        LatLng(_dropoffLocation!.latitude, _dropoffLocation!.longitude),
      ];

      if (!mounted) return;

      setState(() {
        _polylines.clear();
        _polylines.add(
          _mapsService.createPolyline(
            polylineId: 'route',
            points: polylinePoints,
            color: AppColors.primary,
            width: 4,
          ),
        );
      });

      // Adjust camera to show both markers
      _fitBoundsToMarkers();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to calculate route: $e')),
        );
      }
    }
  }

  void _fitBoundsToMarkers() {
    if (_pickupLocation == null || _dropoffLocation == null) return;

    final bounds = LatLngBounds(
      southwest: LatLng(
        _pickupLocation!.latitude < _dropoffLocation!.latitude
            ? _pickupLocation!.latitude
            : _dropoffLocation!.latitude,
        _pickupLocation!.longitude < _dropoffLocation!.longitude
            ? _pickupLocation!.longitude
            : _dropoffLocation!.longitude,
      ),
      northeast: LatLng(
        _pickupLocation!.latitude > _dropoffLocation!.latitude
            ? _pickupLocation!.latitude
            : _dropoffLocation!.latitude,
        _pickupLocation!.longitude > _dropoffLocation!.longitude
            ? _pickupLocation!.longitude
            : _dropoffLocation!.longitude,
      ),
    );

    _mapController?.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 100),
    );
  }

  void _submitRequest() {
    if (!_formKey.currentState!.validate()) return;

    if (_pickupLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a pickup location')),
      );
      return;
    }

    if (_dropoffLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a dropoff location')),
      );
      return;
    }

    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to create a request')),
      );
      return;
    }

    context.read<RequestBloc>().add(
          RequestCreate(
            customerId: authState.user.userId,
            pickupLocation: _pickupLocation!,
            dropoffLocation: _dropoffLocation!,
            itemDescription: _itemDescriptionController.text.trim(),
            notes: _notesController.text.trim().isEmpty
                ? null
                : _notesController.text.trim(),
          ),
        );

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Request created successfully!'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Request'),
        actions: [
          if (_pickupLocation != null && _dropoffLocation != null)
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: _submitRequest,
              tooltip: 'Submit Request',
            ),
        ],
      ),
      body: Column(
        children: [
          // Location selection tabs
          Container(
            color: Colors.grey[100],
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _isSelectingPickup = true;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _isSelectingPickup
                            ? AppColors.primary
                            : Colors.transparent,
                        border: Border(
                          bottom: BorderSide(
                            color: _isSelectingPickup
                                ? AppColors.primary
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.location_on,
                            color: _isSelectingPickup
                                ? Colors.white
                                : Colors.grey[600],
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Pickup',
                            style: TextStyle(
                              color: _isSelectingPickup
                                  ? Colors.white
                                  : Colors.grey[600],
                              fontWeight: _isSelectingPickup
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          if (_pickupLocation != null) ...[
                            const SizedBox(width: 4),
                            Icon(
                              Icons.check_circle,
                              color: _isSelectingPickup
                                  ? Colors.white
                                  : AppColors.success,
                              size: 16,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _isSelectingPickup = false;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: !_isSelectingPickup
                            ? AppColors.primary
                            : Colors.transparent,
                        border: Border(
                          bottom: BorderSide(
                            color: !_isSelectingPickup
                                ? AppColors.primary
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.flag,
                            color: !_isSelectingPickup
                                ? Colors.white
                                : Colors.grey[600],
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Dropoff',
                            style: TextStyle(
                              color: !_isSelectingPickup
                                  ? Colors.white
                                  : Colors.grey[600],
                              fontWeight: !_isSelectingPickup
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          if (_dropoffLocation != null) ...[
                            const SizedBox(width: 4),
                            Icon(
                              Icons.check_circle,
                              color: !_isSelectingPickup
                                  ? Colors.white
                                  : AppColors.success,
                              size: 16,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Map
          Expanded(
            flex: 3,
            child: Stack(
              children: [
                _isLoadingLocation
                    ? const Center(child: CircularProgressIndicator())
                    : GoogleMap(
                        onMapCreated: _onMapCreated,
                        initialCameraPosition: CameraPosition(
                          target: _currentPosition ??
                              const LatLng(6.5244, 3.3792), // Lagos default
                          zoom: 15,
                        ),
                        onTap: _onMapTap,
                        markers: _markers,
                        polylines: _polylines,
                        myLocationEnabled: true,
                        myLocationButtonEnabled: true,
                        mapToolbarEnabled: false,
                      ),
                Positioned(
                  top: 16,
                  left: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      _isSelectingPickup
                          ? 'Tap on the map to select pickup location'
                          : 'Tap on the map to select dropoff location',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Request details form
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.all(16),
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
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    // Distance and fee display
                    if (_estimatedDistance != null && _estimatedFee != null)
                      Container(
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.straighten, color: AppColors.primary),
                                const SizedBox(width: 8),
                                Text(
                                  '${_estimatedDistance!.toStringAsFixed(1)} km',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                const Icon(Icons.payment, color: AppColors.primary),
                                const SizedBox(width: 8),
                                Text(
                                  '₦${_estimatedFee!.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                    // Item description
                    TextFormField(
                      controller: _itemDescriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Item Description *',
                        hintText: 'What are you sending?',
                        prefixIcon: Icon(Icons.inventory_2_outlined),
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 2,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please describe the item';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // Additional notes
                    TextFormField(
                      controller: _notesController,
                      decoration: const InputDecoration(
                        labelText: 'Additional Notes (Optional)',
                        hintText: 'Any special instructions?',
                        prefixIcon: Icon(Icons.note_outlined),
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 2,
                    ),

                    const SizedBox(height: 24),

                    // Submit button
                    ElevatedButton(
                      onPressed: _submitRequest,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Create Request',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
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
    );
  }
}
