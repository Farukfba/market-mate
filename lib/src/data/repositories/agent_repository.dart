import '../services/firebase_realtime_service.dart';
import '../services/firebase_storage_service.dart';
import '../models/agent_model.dart';
import '../models/location_model.dart';
import 'dart:io';

/// Repository for agent operations
class AgentRepository {
  final FirebaseRealtimeService _realtimeService;
  final FirebaseStorageService _storageService;

  AgentRepository({
    required FirebaseRealtimeService realtimeService,
    required FirebaseStorageService storageService,
  })  : _realtimeService = realtimeService,
        _storageService = storageService;

  // ==================== AGENT OPERATIONS ====================

  /// Gets agent by ID
  Future<AgentModel?> getAgent(String agentId) async {
    try {
      return await _realtimeService.getAgent(agentId);
    } catch (e) {
      throw Exception('Failed to get agent: $e');
    }
  }

  /// Streams agent data
  Stream<AgentModel?> streamAgent(String agentId) {
    return _realtimeService.streamAgent(agentId);
  }

  /// Creates agent profile (after user signs up as agent)
  Future<void> createAgentProfile({
    required String agentId,
    required String userId,
    required File selfieFile,
    required File ninFile,
    required File bankDocFile,
    required String bankAccountNumber,
    required String bankName,
  }) async {
    try {
      // Upload documents
      final selfieUrl = await _storageService.uploadAgentSelfie(
        agentId,
        selfieFile,
      );
      final ninUrl = await _storageService.uploadNinDocument(
        agentId,
        ninFile,
      );
      // Note: bankDocUrl uploaded but not currently stored in agent documents
      // Can be added when bank verification document field is added to AgentDocuments
      await _storageService.uploadBankDocument(
        agentId,
        bankDocFile,
      );

      // Create agent model
      final agent = AgentModel(
        agentId: agentId,
        userId: userId,
        verificationStatus: 'pending',
        documents: AgentDocuments(
          selfieUrl: selfieUrl,
          ninNumber: '', // TODO: Add NIN number parameter
          ninDocUrl: ninUrl,
          bankName: bankName,
          accountNumber: bankAccountNumber,
          accountName: '', // TODO: Add account name parameter
        ),
        availability: false,
        currentLocation: null,
        rating: 0.0,
        totalRatings: 0,
        completedTasks: 0,
        serviceAreas: [],
      );

      // Save to database
      await _realtimeService.saveAgent(agent);
    } catch (e) {
      throw Exception('Failed to create agent profile: $e');
    }
  }

  /// Gets all verified agents
  Future<List<AgentModel>> getVerifiedAgents() async {
    try {
      return await _realtimeService.getVerifiedAgents();
    } catch (e) {
      throw Exception('Failed to get verified agents: $e');
    }
  }

  /// Gets available agents
  Future<List<AgentModel>> getAvailableAgents() async {
    try {
      return await _realtimeService.getAvailableAgents();
    } catch (e) {
      throw Exception('Failed to get available agents: $e');
    }
  }

  /// Updates agent location
  Future<void> updateLocation(String agentId, LocationModel location) async {
    try {
      await _realtimeService.updateAgentLocation(
        agentId,
        location.latitude,
        location.longitude,
      );
    } catch (e) {
      throw Exception('Failed to update location: $e');
    }
  }

  /// Updates agent availability
  Future<void> updateAvailability(String agentId, bool available) async {
    try {
      await _realtimeService.updateAgentAvailability(agentId, available);
    } catch (e) {
      throw Exception('Failed to update availability: $e');
    }
  }

  /// Streams pending agents (for admin)
  Stream<List<AgentModel>> streamPendingAgents() {
    return _realtimeService.streamPendingAgents();
  }

  /// Approves agent verification (admin only)
  Future<void> approveAgent(String agentId) async {
    try {
      final agent = await _realtimeService.getAgent(agentId);
      if (agent == null) throw Exception('Agent not found');

      final updatedAgent = agent.copyWith(
        verificationStatus: 'verified',
        availability: true,
      );

      await _realtimeService.saveAgent(updatedAgent);
    } catch (e) {
      throw Exception('Failed to approve agent: $e');
    }
  }

  /// Rejects agent verification (admin only)
  Future<void> rejectAgent(String agentId, String reason) async {
    try {
      final agent = await _realtimeService.getAgent(agentId);
      if (agent == null) throw Exception('Agent not found');

      final updatedAgent = agent.copyWith(
        verificationStatus: 'rejected',
        // Note: rejectionReason should be stored separately if needed
      );

      await _realtimeService.saveAgent(updatedAgent);
    } catch (e) {
      throw Exception('Failed to reject agent: $e');
    }
  }

  /// Finds nearest available agents
  Future<List<AgentModel>> findNearestAgents(
    LocationModel customerLocation, {
    int limit = 10,
    double maxDistanceKm = 50.0,
  }) async {
    try {
      final availableAgents = await getAvailableAgents();

      // Filter agents with location
      final agentsWithLocation = availableAgents
          .where((agent) => agent.currentLocation != null)
          .toList();

      // Calculate distances and sort
      final agentsWithDistance = agentsWithLocation.map((agent) {
        final distance = _calculateDistance(
          customerLocation,
          agent.currentLocation!,
        );
        return {'agent': agent, 'distance': distance};
      }).where((item) {
        return (item['distance'] as double) <= maxDistanceKm;
      }).toList();

      // Sort by distance
      agentsWithDistance.sort((a, b) {
        return (a['distance'] as double).compareTo(b['distance'] as double);
      });

      // Return limited agents
      return agentsWithDistance
          .take(limit)
          .map((item) => item['agent'] as AgentModel)
          .toList();
    } catch (e) {
      throw Exception('Failed to find nearest agents: $e');
    }
  }

  /// Calculates distance between two locations (in km)
  double _calculateDistance(LocationModel loc1, LocationModel loc2) {
    const earthRadius = 6371.0; // km

    final lat1 = loc1.latitude * (3.141592653589793 / 180.0);
    final lat2 = loc2.latitude * (3.141592653589793 / 180.0);
    final dLat = (loc2.latitude - loc1.latitude) * (3.141592653589793 / 180.0);
    final dLon = (loc2.longitude - loc1.longitude) * (3.141592653589793 / 180.0);

    final a = _sin(dLat / 2) * _sin(dLat / 2) +
        _cos(lat1) * _cos(lat2) * _sin(dLon / 2) * _sin(dLon / 2);

    final c = 2 * _asin(_sqrt(a));

    return earthRadius * c;
  }

  double _sin(double x) => x - (x * x * x) / 6 + (x * x * x * x * x) / 120;
  double _cos(double x) => 1 - (x * x) / 2 + (x * x * x * x) / 24;
  double _sqrt(double x) {
    double guess = x / 2;
    for (int i = 0; i < 10; i++) {
      guess = (guess + x / guess) / 2;
    }
    return guess;
  }

  double _asin(double x) => x + (x * x * x) / 6 + (3 * x * x * x * x * x) / 40;
}
