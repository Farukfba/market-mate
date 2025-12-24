import '../services/firebase_realtime_service.dart';
import '../models/rating_model.dart';

/// Repository for rating operations
class RatingRepository {
  final FirebaseRealtimeService _realtimeService;

  RatingRepository({
    required FirebaseRealtimeService realtimeService,
  }) : _realtimeService = realtimeService;

  // ==================== RATING OPERATIONS ====================

  /// Creates a new rating
  Future<String> createRating({
    required String taskId,
    required String customerId,
    required String agentId,
    required double rating,
    String? comment,
  }) async {
    try {
      final ratingModel = RatingModel(
        ratingId: '', // Will be set by service
        taskId: taskId,
        customerId: customerId,
        agentId: agentId,
        rating: rating,
        comment: comment,
        createdAt: DateTime.now().millisecondsSinceEpoch,
      );

      return await _realtimeService.createRating(ratingModel);
    } catch (e) {
      throw Exception('Failed to create rating: $e');
    }
  }

  /// Gets ratings for an agent
  Future<List<RatingModel>> getAgentRatings(String agentId) async {
    try {
      return await _realtimeService.getAgentRatings(agentId);
    } catch (e) {
      throw Exception('Failed to get ratings: $e');
    }
  }

  /// Gets agent's average rating
  Future<double> getAverageRating(String agentId) async {
    try {
      final ratings = await _realtimeService.getAgentRatings(agentId);
      if (ratings.isEmpty) return 0.0;

      final totalRating = ratings.fold<double>(
        0.0,
        (sum, rating) => sum + rating.rating,
      );

      return totalRating / ratings.length;
    } catch (e) {
      return 0.0;
    }
  }

  /// Gets agent's total ratings count
  Future<int> getTotalRatingsCount(String agentId) async {
    try {
      final ratings = await _realtimeService.getAgentRatings(agentId);
      return ratings.length;
    } catch (e) {
      return 0;
    }
  }

  /// Gets rating distribution for agent
  Future<Map<int, int>> getRatingDistribution(String agentId) async {
    try {
      final ratings = await _realtimeService.getAgentRatings(agentId);

      final distribution = <int, int>{
        5: 0,
        4: 0,
        3: 0,
        2: 0,
        1: 0,
      };

      for (final rating in ratings) {
        final stars = rating.rating.round();
        distribution[stars] = (distribution[stars] ?? 0) + 1;
      }

      return distribution;
    } catch (e) {
      return {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    }
  }

  /// Checks if customer has rated a task
  Future<bool> hasCustomerRatedTask({
    required String customerId,
    required String taskId,
  }) async {
    try {
      // Get all ratings and check if any match
      final agent = await _realtimeService.getTask(taskId);
      if (agent == null) return false;

      final ratings = await _realtimeService.getAgentRatings(agent.agentId);
      return ratings.any((r) => r.taskId == taskId && r.customerId == customerId);
    } catch (e) {
      return false;
    }
  }
}
