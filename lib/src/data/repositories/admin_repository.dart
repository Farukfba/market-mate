import '../models/admin_user_model.dart';
import '../models/system_stats_model.dart';
import '../models/agent_model.dart';
import '../models/user_model.dart';
import '../services/firebase_realtime_service.dart';

/// Repository for admin operations
class AdminRepository {
  final FirebaseRealtimeService _realtimeService;

  AdminRepository({
    required FirebaseRealtimeService realtimeService,
  }) : _realtimeService = realtimeService;

  // ==================== ADMIN USER OPERATIONS ====================

  /// Get admin user by user ID
  Future<AdminUserModel?> getAdminUser(String userId) async {
    try {
      final snapshot = await _realtimeService.database
          .ref('admins')
          .orderByChild('userId')
          .equalTo(userId)
          .get();

      if (!snapshot.exists) return null;

      final data = Map<String, dynamic>.from(snapshot.value as Map);
      final adminEntry = data.entries.first;

      return AdminUserModel.fromJson(
        Map<String, dynamic>.from(adminEntry.value as Map),
        adminEntry.key,
      );
    } catch (e) {
      print('Error getting admin user: $e');
      return null;
    }
  }

  /// Check if user is admin
  Future<bool> isAdmin(String userId) async {
    final admin = await getAdminUser(userId);
    return admin != null && admin.isActive;
  }

  /// Update admin last login time
  Future<void> updateAdminLogin(String adminId) async {
    await _realtimeService.database.ref('admins/$adminId').update({
      'lastLoginAt': DateTime.now().millisecondsSinceEpoch,
    });
  }

  // ==================== AGENT VERIFICATION ====================

  /// Get all pending agents for verification
  Stream<List<AgentModel>> streamPendingAgents() {
    return _realtimeService.streamPendingAgents();
  }

  /// Approve agent verification
  Future<void> approveAgent(String agentId, String adminId) async {
    await _realtimeService.database.ref('agents/$agentId').update({
      'verificationStatus': 'approved',
      'verifiedAt': DateTime.now().millisecondsSinceEpoch,
      'verifiedBy': adminId,
    });

    // Log action
    await _logAdminAction(
      adminId: adminId,
      action: 'approve_agent',
      targetId: agentId,
      details: 'Agent approved',
    );
  }

  /// Reject agent verification
  Future<void> rejectAgent(
    String agentId,
    String adminId,
    String reason,
  ) async {
    await _realtimeService.database.ref('agents/$agentId').update({
      'verificationStatus': 'rejected',
      'rejectedAt': DateTime.now().millisecondsSinceEpoch,
      'rejectedBy': adminId,
      'rejectionReason': reason,
    });

    // Log action
    await _logAdminAction(
      adminId: adminId,
      action: 'reject_agent',
      targetId: agentId,
      details: 'Agent rejected: $reason',
    );
  }

  // ==================== USER MANAGEMENT ====================

  /// Get all users with pagination
  Future<List<UserModel>> getAllUsers({int limit = 100}) async {
    try {
      final snapshot = await _realtimeService.database
          .ref('users')
          .limitToFirst(limit)
          .get();

      if (!snapshot.exists) return [];

      final users = <UserModel>[];
      final data = Map<String, dynamic>.from(snapshot.value as Map);

      data.forEach((key, value) {
        users.add(UserModel.fromJson(
          Map<String, dynamic>.from(value as Map),
          key,
        ));
      });

      return users;
    } catch (e) {
      print('Error getting all users: $e');
      return [];
    }
  }

  /// Ban/suspend user
  Future<void> suspendUser(
    String userId,
    String adminId,
    String reason, {
    DateTime? until,
  }) async {
    await _realtimeService.database.ref('users/$userId').update({
      'isSuspended': true,
      'suspendedAt': DateTime.now().millisecondsSinceEpoch,
      'suspendedBy': adminId,
      'suspensionReason': reason,
      if (until != null) 'suspendedUntil': until.millisecondsSinceEpoch,
    });

    // Log action
    await _logAdminAction(
      adminId: adminId,
      action: 'suspend_user',
      targetId: userId,
      details: 'User suspended: $reason',
    );
  }

  /// Unsuspend user
  Future<void> unsuspendUser(String userId, String adminId) async {
    await _realtimeService.database.ref('users/$userId').update({
      'isSuspended': false,
      'unsuspendedAt': DateTime.now().millisecondsSinceEpoch,
      'unsuspendedBy': adminId,
      'suspendedUntil': null,
      'suspensionReason': null,
    });

    // Log action
    await _logAdminAction(
      adminId: adminId,
      action: 'unsuspend_user',
      targetId: userId,
      details: 'User unsuspended',
    );
  }

  // ==================== SYSTEM STATISTICS ====================

  /// Calculate and get system statistics
  Future<SystemStatsModel> getSystemStats() async {
    try {
      // Get all data in parallel
      final results = await Future.wait([
        _getUserCount(),
        _getAgentStats(),
        _getRequestStats(),
      ]);

      final userCount = results[0] as int;
      final agentStats = results[1] as Map<String, int>;
      final requestStats = results[2] as Map<String, dynamic>;

      return SystemStatsModel(
        totalUsers: userCount,
        totalCustomers: userCount - agentStats['total']!,
        totalAgents: agentStats['total']!,
        activeAgents: agentStats['active']!,
        pendingAgents: agentStats['pending']!,
        verifiedAgents: agentStats['verified']!,
        totalRequests: requestStats['total'] as int,
        pendingRequests: requestStats['pending'] as int,
        activeRequests: requestStats['active'] as int,
        completedRequests: requestStats['completed'] as int,
        cancelledRequests: requestStats['cancelled'] as int,
        totalRevenue: requestStats['revenue'] as double,
        todayRevenue: requestStats['todayRevenue'] as double,
        timestamp: DateTime.now().millisecondsSinceEpoch,
      );
    } catch (e) {
      print('Error getting system stats: $e');
      return SystemStatsModel(
        totalUsers: 0,
        totalCustomers: 0,
        totalAgents: 0,
        activeAgents: 0,
        pendingAgents: 0,
        verifiedAgents: 0,
        totalRequests: 0,
        pendingRequests: 0,
        activeRequests: 0,
        completedRequests: 0,
        cancelledRequests: 0,
        totalRevenue: 0.0,
        todayRevenue: 0.0,
        timestamp: DateTime.now().millisecondsSinceEpoch,
      );
    }
  }

  Future<int> _getUserCount() async {
    final snapshot = await _realtimeService.database.ref('users').get();
    if (!snapshot.exists) return 0;
    final data = Map<String, dynamic>.from(snapshot.value as Map);
    return data.length;
  }

  Future<Map<String, int>> _getAgentStats() async {
    final snapshot = await _realtimeService.database.ref('agents').get();
    if (!snapshot.exists) {
      return {'total': 0, 'active': 0, 'pending': 0, 'verified': 0};
    }

    final agents = Map<String, dynamic>.from(snapshot.value as Map);
    int total = agents.length;
    int active = 0;
    int pending = 0;
    int verified = 0;

    agents.forEach((key, value) {
      final agent = Map<String, dynamic>.from(value as Map);
      if (agent['availability'] == true) active++;
      if (agent['verificationStatus'] == 'pending') pending++;
      if (agent['verificationStatus'] == 'approved') verified++;
    });

    return {
      'total': total,
      'active': active,
      'pending': pending,
      'verified': verified,
    };
  }

  Future<Map<String, dynamic>> _getRequestStats() async {
    final snapshot = await _realtimeService.database.ref('requests').get();
    if (!snapshot.exists) {
      return {
        'total': 0,
        'pending': 0,
        'active': 0,
        'completed': 0,
        'cancelled': 0,
        'revenue': 0.0,
        'todayRevenue': 0.0,
      };
    }

    final requests = Map<String, dynamic>.from(snapshot.value as Map);
    int total = requests.length;
    int pending = 0;
    int active = 0;
    int completed = 0;
    int cancelled = 0;
    double revenue = 0.0;
    double todayRevenue = 0.0;

    final todayStart =
        DateTime.now().subtract(const Duration(days: 1)).millisecondsSinceEpoch;

    requests.forEach((key, value) {
      final request = Map<String, dynamic>.from(value as Map);
      final status = request['status'] as String?;
      final fee = (request['estimatedFee'] as num?)?.toDouble() ?? 0.0;
      final createdAt = request['createdAt'] as int? ?? 0;

      if (status == 'pending') pending++;
      if (status == 'assigned' || status == 'in_progress') active++;
      if (status == 'completed') {
        completed++;
        revenue += fee;
        if (createdAt >= todayStart) todayRevenue += fee;
      }
      if (status == 'cancelled') cancelled++;
    });

    return {
      'total': total,
      'pending': pending,
      'active': active,
      'completed': completed,
      'cancelled': cancelled,
      'revenue': revenue,
      'todayRevenue': todayRevenue,
    };
  }

  // ==================== ADMIN ACTIONS LOG ====================

  /// Log admin action for audit trail
  Future<void> _logAdminAction({
    required String adminId,
    required String action,
    required String targetId,
    required String details,
  }) async {
    final logRef = _realtimeService.database.ref('admin_logs').push();
    await logRef.set({
      'adminId': adminId,
      'action': action,
      'targetId': targetId,
      'details': details,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  /// Get recent admin actions
  Future<List<Map<String, dynamic>>> getRecentActions({int limit = 50}) async {
    try {
      final snapshot = await _realtimeService.database
          .ref('admin_logs')
          .orderByChild('timestamp')
          .limitToLast(limit)
          .get();

      if (!snapshot.exists) return [];

      final logs = <Map<String, dynamic>>[];
      final data = Map<String, dynamic>.from(snapshot.value as Map);

      data.forEach((key, value) {
        logs.add(Map<String, dynamic>.from(value as Map));
      });

      // Sort by timestamp descending
      logs.sort(
          (a, b) => (b['timestamp'] as int).compareTo(a['timestamp'] as int));

      return logs;
    } catch (e) {
      print('Error getting recent actions: $e');
      return [];
    }
  }
}
