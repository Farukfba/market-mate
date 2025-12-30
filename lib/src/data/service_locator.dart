import 'services/firebase_realtime_service.dart';
import 'services/firestore_chat_service.dart';
import 'services/location_service.dart';
import 'services/fcm_service.dart';
import 'services/maps_service.dart';
import 'services/firebase_storage_service.dart';
import 'services/base64_image_service.dart';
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
import 'repositories/payment_repository.dart';
import 'repositories/analytics_repository.dart';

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
  late final Base64ImageService imageService;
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
  late final PaymentRepository paymentRepository;
  late final AnalyticsRepository analyticsRepository;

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
    imageService = Base64ImageService();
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
      imageService: imageService,
    );

    agentRepository = AgentRepository(
      realtimeService: realtimeService,
      imageService: imageService,
    );

    requestRepository = RequestRepository(
      realtimeService: realtimeService,
    );

    taskRepository = TaskRepository(
      realtimeService: realtimeService,
    );

    chatRepository = ChatRepository(
      chatService: chatService,
      imageService: imageService,
    );
    ratingRepository = RatingRepository(
      realtimeService: realtimeService,
    );

    adminRepository = AdminRepository(
      realtimeService: realtimeService,
    );

    paymentRepository = PaymentRepository(
      realtimeService,
    );

    analyticsRepository = AnalyticsRepository(
      realtimeService,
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
