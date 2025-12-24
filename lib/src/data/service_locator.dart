import 'services/firebase_realtime_service.dart';
import 'services/firestore_chat_service.dart';
import 'services/location_service.dart';
import 'services/fcm_service.dart';
import 'services/maps_service.dart';
import 'services/firebase_storage_service.dart';
import 'services/notification_helper.dart';
import 'services/auto_assignment_service.dart';
import 'repositories/auth_repository.dart';
import 'repositories/user_repository.dart';
import 'repositories/agent_repository.dart';
import 'repositories/request_repository.dart';
import 'repositories/task_repository.dart';
import 'repositories/chat_repository.dart';
import 'repositories/rating_repository.dart';
import 'repositories/admin_repository.dart';

/// Dependency injection container
class ServiceLocator {
  // Singleton instance
  static final ServiceLocator _instance = ServiceLocator._internal();
  factory ServiceLocator() => _instance;
  ServiceLocator._internal();

  // Services
  late final FirebaseRealtimeService realtimeService;
  late final FirestoreChatService chatService;
  late final LocationService locationService;
  late final FcmService fcmService;
  late final MapsService mapsService;
  late final FirebaseStorageService storageService;
  late final NotificationHelper notificationHelper;
  late final AutoAssignmentService autoAssignmentService;

  // Repositories
  late final AuthRepository authRepository;
  late final UserRepository userRepository;
  late final AgentRepository agentRepository;
  late final RequestRepository requestRepository;
  late final TaskRepository taskRepository;
  late final ChatRepository chatRepository;
  late final RatingRepository ratingRepository;
  late final AdminRepository adminRepository;

  bool _initialized = false;

  /// Initializes all services and repositories
  Future<void> initialize() async {
    if (_initialized) return;

    // Initialize services
    realtimeService = FirebaseRealtimeService();
    chatService = FirestoreChatService();
    locationService = LocationService();
    fcmService = FcmService();
    mapsService = MapsService();
    storageService = FirebaseStorageService();
    notificationHelper = NotificationHelper(realtimeService: realtimeService);
    autoAssignmentService = AutoAssignmentService(
      realtimeService: realtimeService,
      notificationHelper: notificationHelper,
    );

    // Initialize FCM
    await fcmService.initialize();

    // Initialize repositories
    authRepository = AuthRepository(
      realtimeService: realtimeService,
      fcmService: fcmService,
    );

    userRepository = UserRepository(
      realtimeService: realtimeService,
      storageService: storageService,
    );

    agentRepository = AgentRepository(
      realtimeService: realtimeService,
      storageService: storageService,
    );

    requestRepository = RequestRepository(
      realtimeService: realtimeService,
    );

    taskRepository = TaskRepository(
      realtimeService: realtimeService,
    );

    chatRepository = ChatRepository(
      chatService: chatService,
      storageService: storageService,
    );
    ratingRepository = RatingRepository(
      realtimeService: realtimeService,
    );

    adminRepository = AdminRepository(
      realtimeService: realtimeService,
    );

    // Enable database persistence
    // Enable database persistence
    realtimeService.setPersistence(true);

    _initialized = true;
  }

  /// Resets the service locator (for testing)
  void reset() {
    _initialized = false;
  }
}
