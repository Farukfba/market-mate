import '../services/firebase_realtime_service.dart';
import '../models/request_model.dart';
import '../models/location_model.dart';

/// Repository for request operations
class RequestRepository {
  final FirebaseRealtimeService _realtimeService;

  RequestRepository({
    required FirebaseRealtimeService realtimeService,
  }) : _realtimeService = realtimeService;

  // Helper method to convert map to RequestModel
  RequestModel fromMap(String id, Map<String, dynamic> map) {
    return RequestModel.fromJson(map, id);
  }

  // ==================== REQUEST OPERATIONS ====================

  /// Creates a new request
  Future<String> createRequest({
    required String customerId,
    required LocationModel pickupLocation,
    required LocationModel dropoffLocation,
    required String itemDescription,
    String? itemPhotoUrl,
    String? notes,
  }) async {
    try {
      print(
          '🔵 [RequestRepository] Creating request for customer: $customerId');
      final request = RequestModel(
        requestId: '', // Will be set by service
        customerId: customerId,
        pickupLocation: pickupLocation,
        dropoffLocation: dropoffLocation,
        itemDescription: itemDescription,
        requestedTime: DateTime.now().millisecondsSinceEpoch,
        status: 'pending',
        assignedAgentId: null,
        createdAt: DateTime.now().millisecondsSinceEpoch,
        estimatedFee: 0.0, // Will be calculated
      );

      final requestId = await _realtimeService.createRequest(request);
      print('🟢 [RequestRepository] Request created with ID: $requestId');
      return requestId;
    } catch (e) {
      print('🔴 [RequestRepository] Failed to create request: $e');
      throw Exception('Failed to create request: $e');
    }
  }

  /// Gets a request by ID
  Future<RequestModel?> getRequest(String requestId) async {
    try {
      return await _realtimeService.getRequest(requestId);
    } catch (e) {
      throw Exception('Failed to get request: $e');
    }
  }

  /// Streams request data
  Stream<RequestModel?> streamRequest(String requestId) {
    return _realtimeService.streamRequest(requestId);
  }

  /// Streams customer's requests
  Stream<List<RequestModel>> streamCustomerRequests(String customerId) {
    print(
        '🔵 [RequestRepository] Streaming requests for customer: $customerId');
    return _realtimeService.streamCustomerRequests(customerId);
  }

  /// Updates request status
  Future<void> updateStatus(String requestId, String status) async {
    try {
      await _realtimeService.updateRequestStatus(requestId, status);
    } catch (e) {
      throw Exception('Failed to update request status: $e');
    }
  }

  /// Assigns agent to request
  Future<void> assignAgent(String requestId, String agentId) async {
    try {
      await _realtimeService.assignAgentToRequest(requestId, agentId);
    } catch (e) {
      throw Exception('Failed to assign agent: $e');
    }
  }

  /// Cancels request
  Future<void> cancelRequest(String requestId) async {
    try {
      await _realtimeService.updateRequestStatus(requestId, 'cancelled');
    } catch (e) {
      throw Exception('Failed to cancel request: $e');
    }
  }

  /// Deletes request
  Future<void> deleteRequest(String requestId) async {
    try {
      await _realtimeService.deleteRequest(requestId);
    } catch (e) {
      throw Exception('Failed to delete request: $e');
    }
  }

  /// Gets pending requests count for customer
  Future<int> getPendingRequestsCount(String customerId) async {
    try {
      return await _realtimeService
          .streamCustomerRequests(customerId)
          .first
          .then((requests) =>
              requests.where((r) => r.status == 'pending').length);
    } catch (e) {
      return 0;
    }
  }

  /// Gets active requests count for customer
  Future<int> getActiveRequestsCount(String customerId) async {
    try {
      return await _realtimeService
          .streamCustomerRequests(customerId)
          .first
          .then((requests) => requests
              .where((r) =>
                  r.status == 'pending' ||
                  r.status == 'assigned' ||
                  r.status == 'in_progress')
              .length);
    } catch (e) {
      return 0;
    }
  }
}
