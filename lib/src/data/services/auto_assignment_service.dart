import 'package:geolocator/geolocator.dart';
import '../models/agent_model.dart';
import '../models/request_model.dart';
import 'firebase_realtime_service.dart';
import 'notification_helper.dart';

/// Service for automatically assigning requests to the nearest available agent
class AutoAssignmentService {
  final FirebaseRealtimeService _realtimeService;
  final NotificationHelper _notificationHelper;

  AutoAssignmentService({
    required FirebaseRealtimeService realtimeService,
    required NotificationHelper notificationHelper,
  })  : _realtimeService = realtimeService,
        _notificationHelper = notificationHelper;

  /// Automatically assign a request to the nearest available agent
  /// Returns the assigned agent's ID if successful, null otherwise
  Future<String?> autoAssignRequest(RequestModel request) async {
    try {
      print('🤖 Starting auto-assignment for request: ${request.requestId}');

      // Get all available agents
      print('🔍 Fetching all agents...');
      final agents = await _realtimeService.getAllAgents();
      print('🔍 Total agents: ${agents.length}');

      final availableAgents =
          agents.where((agent) => agent.isAvailable == true).toList();

      if (availableAgents.isEmpty) {
        print('❌ No available agents found');
        return null;
      }

      print('✅ Found ${availableAgents.length} available agents');

      // Find nearest agent to pickup location
      print('🔍 Finding nearest agent...');
      final nearestAgent = await _findNearestAgent(
        availableAgents,
        request.pickupLocation.latitude,
        request.pickupLocation.longitude,
      );

      if (nearestAgent == null) {
        print('❌ Could not determine nearest agent');
        return null;
      }

      print('✅ Nearest agent: ${nearestAgent.agentId}');

      // Assign request to agent
      print('🔍 Assigning request to agent...');
      await _assignRequestToAgent(request, nearestAgent.agentId);

      print('✅ Request assigned successfully to ${nearestAgent.agentId}');

      // Send notification to agent
      try {
        print('🔍 Sending notification...');
        await _notificationHelper.sendRequestAssignedNotification(
          agentId: nearestAgent.agentId,
          request: request,
        );
      } catch (e) {
        print('⚠️ Failed to send assignment notification: $e');
      }

      return nearestAgent.agentId;
    } catch (e, stackTrace) {
      print('❌ Auto-assignment failed: $e');
      print('❌ Stack trace: $stackTrace');
      return null;
    }
  }

  /// Find the nearest agent to a given location
  Future<AgentModel?> _findNearestAgent(
    List<AgentModel> agents,
    double targetLat,
    double targetLng,
  ) async {
    if (agents.isEmpty) return null;

    AgentModel? nearestAgent;
    double shortestDistance = double.infinity;

    for (final agent in agents) {
      // Skip agents without location
      if (agent.currentLatitude == null || agent.currentLongitude == null) {
        print('⚠️ Skipping agent ${agent.agentId} - no location data');
        continue;
      }

      // Calculate distance from agent to pickup location
      final distance = Geolocator.distanceBetween(
        agent.currentLatitude!,
        agent.currentLongitude!,
        targetLat,
        targetLng,
      );

      print(
          '📍 Agent ${agent.agentId}: ${(distance / 1000).toStringAsFixed(2)} km away');

      if (distance < shortestDistance) {
        shortestDistance = distance;
        nearestAgent = agent;
      }
    }

    if (nearestAgent != null) {
      print(
          '🎯 Nearest agent: ${nearestAgent.agentId} at ${(shortestDistance / 1000).toStringAsFixed(2)} km');
    }

    return nearestAgent;
  }

  /// Assign a request to a specific agent
  Future<void> _assignRequestToAgent(
      RequestModel request, String agentId) async {
    // Update request with assigned agent
    await _realtimeService.database
        .ref('requests/${request.requestId}')
        .update({
      'assignedAgentId': agentId,
      'status': 'assigned',
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    });

    // Create task for the agent
    final taskRef = _realtimeService.database.ref('tasks').push();
    await taskRef.set({
      'taskId': taskRef.key,
      'requestId': request.requestId,
      'agentId': agentId,
      'customerId': request.customerId,
      'status': 'assigned',
      'earnings': request.estimatedFee,
      'createdAt': DateTime.now().millisecondsSinceEpoch,
      'acceptedAt': null,
      'completedAt': null,
    });

    print('✅ Task created for agent: ${taskRef.key}');
  }

  /// Check if there are any available agents
  Future<bool> hasAvailableAgents() async {
    try {
      final agents = await _realtimeService.getAllAgents();
      return agents.any((agent) => agent.isAvailable == true);
    } catch (e) {
      print('❌ Error checking available agents: $e');
      return false;
    }
  }

  /// Get count of available agents
  Future<int> getAvailableAgentsCount() async {
    try {
      final agents = await _realtimeService.getAllAgents();
      return agents.where((agent) => agent.isAvailable == true).length;
    } catch (e) {
      print('❌ Error getting available agents count: $e');
      return 0;
    }
  }
}
