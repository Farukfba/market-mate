import 'package:firebase_database/firebase_database.dart';
import '../models/user_model.dart';
import '../models/agent_model.dart';
import '../models/request_model.dart';
import '../models/task_model.dart';
import '../models/rating_model.dart';
import '../models/earnings_model.dart';
import '../service_locator.dart';

/// Firebase Realtime Database service for all data operations
class FirebaseRealtimeService {
  final FirebaseDatabase _database = FirebaseDatabase.instance;

  // Expose database for debugging
  FirebaseDatabase get database => _database;

  // Database references
  DatabaseReference get _usersRef => _database.ref('users');
  DatabaseReference get _agentsRef => _database.ref('agents');
  DatabaseReference get _requestsRef => _database.ref('requests');
  DatabaseReference get _tasksRef => _database.ref('tasks');
  DatabaseReference get _ratingsRef => _database.ref('ratings');
  DatabaseReference get _earningsRef => _database.ref('earnings');

  // Helper to convert Firebase data to Map<String, dynamic>
  Map<String, dynamic> _convertToMap(dynamic data) {
    if (data is Map) {
      return Map<String, dynamic>.from(
        data.map((key, value) {
          if (value is Map) {
            return MapEntry(key.toString(), _convertToMap(value));
          } else if (value is List) {
            return MapEntry(
              key.toString(),
              value.map((e) => e is Map ? _convertToMap(e) : e).toList(),
            );
          }
          return MapEntry(key.toString(), value);
        }),
      );
    }
    return {};
  }

  // ==================== USER OPERATIONS ====================

  /// Creates or updates a user
  Future<void> saveUser(UserModel user) async {
    await _usersRef.child(user.userId).set(user.toJson());
  }

  /// Gets a user by ID
  Future<UserModel?> getUser(String userId) async {
    final snapshot = await _usersRef.child(userId).get();
    if (!snapshot.exists) return null;
    return UserModel.fromJson(
      _convertToMap(snapshot.value),
      userId,
    );
  }

  /// Streams user data
  Stream<UserModel?> streamUser(String userId) {
    return _usersRef.child(userId).onValue.map((event) {
      if (!event.snapshot.exists) return null;
      return UserModel.fromJson(
        _convertToMap(event.snapshot.value),
        userId,
      );
    });
  }

  /// Updates user FCM token
  Future<void> updateUserFCMToken(String userId, String token) async {
    await _usersRef.child(userId).update({'fcmToken': token});
  }

  /// Deletes a user
  Future<void> deleteUser(String userId) async {
    await _usersRef.child(userId).remove();
  }

  // ==================== AGENT OPERATIONS ====================

  /// Creates or updates an agent profile
  Future<void> saveAgent(AgentModel agent) async {
    await _agentsRef.child(agent.agentId).set(agent.toJson());
  }

  /// Gets an agent by ID
  Future<AgentModel?> getAgent(String agentId) async {
    final snapshot = await _agentsRef.child(agentId).get();
    if (!snapshot.exists) return null;
    return AgentModel.fromJson(
      _convertToMap(snapshot.value),
      agentId,
    );
  }

  /// Streams agent data
  Stream<AgentModel?> streamAgent(String agentId) {
    return _agentsRef.child(agentId).onValue.map((event) {
      if (!event.snapshot.exists) return null;
      return AgentModel.fromJson(
        _convertToMap(event.snapshot.value),
        agentId,
      );
    });
  }

  /// Gets all agents (regardless of status)
  Future<List<AgentModel>> getAllAgents() async {
    final snapshot = await _agentsRef.get();

    if (!snapshot.exists) return [];

    final agents = <AgentModel>[];
    final data = _convertToMap(snapshot.value);

    data.forEach((key, value) {
      agents.add(AgentModel.fromJson(
        _convertToMap(value),
        key,
      ));
    });

    return agents;
  }

  /// Gets all verified agents
  Future<List<AgentModel>> getVerifiedAgents() async {
    final snapshot = await _agentsRef
        .orderByChild('verificationStatus')
        .equalTo('verified')
        .get();

    if (!snapshot.exists) return [];

    final agents = <AgentModel>[];
    final data = _convertToMap(snapshot.value);

    data.forEach((key, value) {
      agents.add(AgentModel.fromJson(
        _convertToMap(value),
        key,
      ));
    });

    return agents;
  }

  /// Gets available agents (verified and currently available)
  Future<List<AgentModel>> getAvailableAgents() async {
    final verifiedAgents = await getVerifiedAgents();
    return verifiedAgents.where((agent) => agent.isAvailable).toList();
  }

  /// Updates agent location
  Future<void> updateAgentLocation(
    String agentId,
    double latitude,
    double longitude,
  ) async {
    await _agentsRef.child(agentId).update({
      'currentLocation': {
        'latitude': latitude,
        'longitude': longitude,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
    });
  }

  /// Updates agent availability
  Future<void> updateAgentAvailability(String agentId, bool available) async {
    await _agentsRef.child(agentId).update({'availability': available});
  }

  /// Streams pending agents (for admin)
  Stream<List<AgentModel>> streamPendingAgents() {
    return _agentsRef
        .orderByChild('verificationStatus')
        .equalTo('pending')
        .onValue
        .map((event) {
      if (!event.snapshot.exists) return <AgentModel>[];

      final agents = <AgentModel>[];
      final data = _convertToMap(event.snapshot.value);

      data.forEach((key, value) {
        agents.add(AgentModel.fromJson(
          _convertToMap(value),
          key,
        ));
      });

      return agents;
    });
  }

  // ==================== REQUEST OPERATIONS ====================

  /// Creates a new request
  Future<String> createRequest(RequestModel request) async {
    print('🔵 [FirebaseRTDB] Creating request in database');
    final newRef = _requestsRef.push();
    final requestWithId = request.copyWith(requestId: newRef.key!);
    print('🟡 [FirebaseRTDB] Request ID: ${newRef.key}');
    print('   Customer ID: ${request.customerId}');
    print('   Item: ${request.itemDescription}');
    await newRef.set(requestWithId.toJson());
    print('🟢 [FirebaseRTDB] Request saved to database');
    return newRef.key!;
  }

  /// Gets a request by ID
  Future<RequestModel?> getRequest(String requestId) async {
    final snapshot = await _requestsRef.child(requestId).get();
    if (!snapshot.exists) return null;
    return RequestModel.fromJson(
      _convertToMap(snapshot.value),
      requestId,
    );
  }

  /// Streams request data
  Stream<RequestModel?> streamRequest(String requestId) {
    return _requestsRef.child(requestId).onValue.map((event) {
      if (!event.snapshot.exists) return null;
      return RequestModel.fromJson(
        _convertToMap(event.snapshot.value),
        requestId,
      );
    });
  }

  /// Gets customer's requests
  Stream<List<RequestModel>> streamCustomerRequests(String customerId) {
    print(
        '🔵 [FirebaseRTDB] Setting up stream for customer requests: $customerId');

    // Debug: Get ALL requests to see what's in the database
    _requestsRef.get().then((snapshot) {
      if (snapshot.exists) {
        final allData = _convertToMap(snapshot.value);
        print('🔍 [DEBUG] Total requests in database: ${allData.length}');
        allData.forEach((key, value) {
          final data = Map<String, dynamic>.from(value as Map);
          print('  🔍 Request $key:');
          print('    - customerId: ${data['customerId']}');
          print('    - status: ${data['status']}');
          print('    - item: ${data['itemDescription']}');
        });
      } else {
        print('🔍 [DEBUG] No requests exist in database at all!');
      }
    });

    return _requestsRef
        .orderByChild('customerId')
        .equalTo(customerId)
        .onValue
        .map((event) {
      print('🔷 [FirebaseRTDB] Snapshot received for customer: $customerId');
      if (!event.snapshot.exists) {
        print('⚠️ [FirebaseRTDB] No requests found for customer: $customerId');
        return <RequestModel>[];
      }

      final requests = <RequestModel>[];
      final data = _convertToMap(event.snapshot.value);
      print('🟢 [FirebaseRTDB] Found ${data.length} requests in snapshot');

      data.forEach((key, value) {
        try {
          final requestData = value is Map
              ? _convertToMap(value)
              : value as Map<String, dynamic>;
          final request = RequestModel.fromJson(requestData, key);
          requests.add(request);
          print(
              '  ✅ Request $key: ${request.status} - ${request.itemDescription}');
        } catch (e, stackTrace) {
          print('  ❌ Error parsing request $key: $e');
          print('  Stack trace: $stackTrace');
        }
      });

      // Sort by creation time (newest first)
      requests.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      print('🟢 [FirebaseRTDB] Returning ${requests.length} parsed requests');
      return requests;
    });
  }

  /// Updates request status
  Future<void> updateRequestStatus(String requestId, String status) async {
    await _requestsRef.child(requestId).update({
      'status': status,
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    });
  }

  /// Assigns agent to request
  Future<void> assignAgentToRequest(String requestId, String agentId) async {
    await _requestsRef.child(requestId).update({
      'assignedAgentId': agentId,
      'status': 'assigned',
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    });
  }

  /// Deletes a request
  Future<void> deleteRequest(String requestId) async {
    await _requestsRef.child(requestId).remove();
  }

  // ==================== TASK OPERATIONS ====================

  /// Creates a new task
  Future<String> createTask(TaskModel task) async {
    final newRef = _tasksRef.push();
    final taskWithId = task.copyWith(taskId: newRef.key!);
    await newRef.set(taskWithId.toJson());
    return newRef.key!;
  }

  /// Gets a task by ID
  Future<TaskModel?> getTask(String taskId) async {
    final snapshot = await _tasksRef.child(taskId).get();
    if (!snapshot.exists) return null;
    return TaskModel.fromJson(
      _convertToMap(snapshot.value),
      taskId,
    );
  }

  /// Streams task data
  Stream<TaskModel?> streamTask(String taskId) {
    return _tasksRef.child(taskId).onValue.map((event) {
      if (!event.snapshot.exists) return null;
      return TaskModel.fromJson(
        _convertToMap(event.snapshot.value),
        taskId,
      );
    });
  }

  /// Streams agent's tasks
  Stream<List<TaskModel>> streamAgentTasks(String agentId) {
    print('🔵 [FirebaseRTDB] Setting up stream for agent tasks: $agentId');
    return _tasksRef
        .orderByChild('agentId')
        .equalTo(agentId)
        .onValue
        .map((event) {
      print('🔷 [FirebaseRTDB] Snapshot received for agent: $agentId');
      if (!event.snapshot.exists) {
        print('⚠️ [FirebaseRTDB] No tasks found for agent: $agentId');
        return <TaskModel>[];
      }

      final tasks = <TaskModel>[];
      final data = _convertToMap(event.snapshot.value);
      print('🟢 [FirebaseRTDB] Found ${data.length} tasks in snapshot');

      data.forEach((key, value) {
        try {
          final taskData = value is Map
              ? _convertToMap(value)
              : value as Map<String, dynamic>;
          final task = TaskModel.fromJson(taskData, key);
          tasks.add(task);
          print('  ✅ Task $key: ${task.status} - Earnings: ₦${task.earnings}');
        } catch (e, stackTrace) {
          print('  ❌ Error parsing task $key: $e');
          print('  Stack trace: $stackTrace');
        }
      });

      // Sort by creation time (newest first)
      tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      print('🟢 [FirebaseRTDB] Returning ${tasks.length} parsed tasks');
      return tasks;
    });
  }

  /// Streams customer's tasks
  Stream<List<TaskModel>> streamCustomerTasks(String customerId) {
    return _tasksRef
        .orderByChild('customerId')
        .equalTo(customerId)
        .onValue
        .map((event) {
      if (!event.snapshot.exists) return <TaskModel>[];

      final tasks = <TaskModel>[];
      final data = _convertToMap(event.snapshot.value);

      data.forEach((key, value) {
        try {
          final taskData = value is Map
              ? _convertToMap(value)
              : value as Map<String, dynamic>;
          tasks.add(TaskModel.fromJson(taskData, key));
        } catch (e) {
          print('  ❌ Error parsing customer task $key: $e');
        }
      });

      tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return tasks;
    });
  }

  /// Updates task status
  Future<void> updateTaskStatus(String taskId, String status) async {
    // First, get the task to find the associated request
    final taskSnapshot = await _tasksRef.child(taskId).once();
    if (!taskSnapshot.snapshot.exists) {
      throw Exception('Task not found');
    }

    final taskData =
        Map<String, dynamic>.from(taskSnapshot.snapshot.value as Map);
    final requestId = taskData['requestId'] as String?;

    // Update task status
    final updates = <String, dynamic>{
      'status': status,
    };

    if (status == 'accepted') {
      updates['acceptedAt'] = DateTime.now().millisecondsSinceEpoch;
    } else if (status == 'completed') {
      updates['completedAt'] = DateTime.now().millisecondsSinceEpoch;
    }

    await _tasksRef.child(taskId).update(updates);

    // Sync status to the associated request
    if (requestId != null) {
      await _requestsRef.child(requestId).update({'status': status});

      // Send notification to customer for important status changes
      if (status == 'in_progress' || status == 'completed') {
        try {
          // Get request to find customer ID
          final requestSnapshot = await _requestsRef.child(requestId).once();
          if (requestSnapshot.snapshot.exists) {
            final requestData = Map<String, dynamic>.from(
                requestSnapshot.snapshot.value as Map);
            final customerId = requestData['customerId'] as String?;

            if (customerId != null) {
              // Send status update notification
              await ServiceLocator()
                  .notificationHelper
                  .sendTaskStatusUpdateNotification(
                    customerId: customerId,
                    status: status,
                    requestId: requestId,
                  );

              // If completed, also send delivery completed notification (prompts for rating)
              if (status == 'completed') {
                await ServiceLocator()
                    .notificationHelper
                    .sendDeliveryCompletedNotification(
                      customerId: customerId,
                      requestId: requestId,
                    );
              }
            }
          }
        } catch (e) {
          print('🟡 Failed to send status notification: $e');
          // Don't block status update if notification fails
        }
      }
    }
  }

  /// Updates task earnings
  Future<void> updateTaskEarnings(String taskId, double earnings) async {
    await _tasksRef.child(taskId).update({'earnings': earnings});
  }

  // ==================== RATING OPERATIONS ====================

  /// Creates a new rating
  Future<String> createRating(RatingModel rating) async {
    final newRef = _ratingsRef.push();
    final ratingWithId = rating.copyWith(ratingId: newRef.key!);
    await newRef.set(ratingWithId.toJson());

    // Update agent's average rating
    await _updateAgentRating(rating.agentId);

    return newRef.key!;
  }

  /// Gets ratings for an agent
  Future<List<RatingModel>> getAgentRatings(String agentId) async {
    final snapshot =
        await _ratingsRef.orderByChild('agentId').equalTo(agentId).get();

    if (!snapshot.exists) return [];

    final ratings = <RatingModel>[];
    final data = _convertToMap(snapshot.value);

    data.forEach((key, value) {
      ratings.add(RatingModel.fromJson(
        _convertToMap(value),
        key,
      ));
    });

    // Sort by creation time (newest first)
    ratings.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return ratings;
  }

  /// Updates agent's average rating
  Future<void> _updateAgentRating(String agentId) async {
    final ratings = await getAgentRatings(agentId);
    if (ratings.isEmpty) return;

    final totalRating = ratings.fold<double>(
      0.0,
      (sum, rating) => sum + rating.rating,
    );
    final averageRating = totalRating / ratings.length;

    await _agentsRef.child(agentId).update({
      'rating': double.parse(averageRating.toStringAsFixed(2)),
      'totalRatings': ratings.length,
    });
  }

  // ==================== EARNINGS OPERATIONS ====================

  /// Gets agent earnings
  Future<EarningsModel?> getAgentEarnings(String agentId) async {
    final snapshot = await _earningsRef.child(agentId).get();
    if (!snapshot.exists) {
      // Initialize earnings for new agent
      final earnings = EarningsModel(
        agentId: agentId,
        totalEarnings: 0.0,
        pendingEarnings: 0.0,
        completedTasks: 0,
        lastUpdated: DateTime.now().millisecondsSinceEpoch,
      );
      await _earningsRef.child(agentId).set(earnings.toJson());
      return earnings;
    }

    return EarningsModel.fromJson(
      _convertToMap(snapshot.value),
      agentId,
    );
  }

  /// Streams agent earnings
  Stream<EarningsModel> streamAgentEarnings(String agentId) {
    return _earningsRef.child(agentId).onValue.map((event) {
      if (!event.snapshot.exists) {
        return EarningsModel(
          agentId: agentId,
          totalEarnings: 0.0,
          pendingEarnings: 0.0,
          completedTasks: 0,
          lastUpdated: DateTime.now().millisecondsSinceEpoch,
        );
      }

      return EarningsModel.fromJson(
        Map<String, dynamic>.from(event.snapshot.value as Map),
        agentId,
      );
    });
  }

  /// Adds earnings when task is completed
  Future<void> addEarnings(String agentId, double amount) async {
    final earnings = await getAgentEarnings(agentId);
    if (earnings == null) return;

    await _earningsRef.child(agentId).update({
      'totalEarnings': earnings.totalEarnings + amount,
      'pendingEarnings': earnings.pendingEarnings + amount,
      'completedTasks': earnings.completedTasks + 1,
      'lastUpdated': DateTime.now().millisecondsSinceEpoch,
    });
  }

  /// Releases pending earnings (marks as paid)
  Future<void> releasePendingEarnings(String agentId) async {
    final earnings = await getAgentEarnings(agentId);
    if (earnings == null) return;

    await _earningsRef.child(agentId).update({
      'pendingEarnings': 0.0,
      'lastUpdated': DateTime.now().millisecondsSinceEpoch,
    });
  }

  // ==================== UTILITY OPERATIONS ====================

  /// Sets connection persistence
  void setPersistence(bool enabled) {
    _database.setPersistenceEnabled(enabled);
  }

  /// Goes offline
  void goOffline() {
    _database.goOffline();
  }

  /// Goes online
  void goOnline() {
    _database.goOnline();
  }
}
