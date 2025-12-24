/// Application-wide constants for MarketMate
class AppConstants {
  AppConstants._();

  // App Information
  static const String appName = 'MarketMate';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Connect. Deliver. Earn.';

  // User Roles
  static const String roleCustomer = 'customer';
  static const String roleAgent = 'agent';
  static const String roleAdmin = 'admin';

  // Request Status
  static const String requestStatusPending = 'pending';
  static const String requestStatusAssigned = 'assigned';
  static const String requestStatusInProgress = 'in_progress';
  static const String requestStatusCompleted = 'completed';
  static const String requestStatusCancelled = 'cancelled';

  // Task Status
  static const String taskStatusAssigned = 'assigned';
  static const String taskStatusAccepted = 'accepted';
  static const String taskStatusEnRoute = 'en_route';
  static const String taskStatusArrived = 'arrived';
  static const String taskStatusInProgress = 'in_progress';
  static const String taskStatusCompleted = 'completed';
  static const String taskStatusCancelled = 'cancelled';

  // Agent Verification Status
  static const String verificationPending = 'pending';
  static const String verificationApproved = 'approved';
  static const String verificationRejected = 'rejected';

  // Message Types
  static const String messageTypeText = 'text';
  static const String messageTypeImage = 'image';
  static const String messageTypeLocation = 'location';

  // Notification Types
  static const String notifTypeNewRequest = 'new_request';
  static const String notifTypeAgentAssigned = 'agent_assigned';
  static const String notifTypeTaskAccepted = 'task_accepted';
  static const String notifTypeAgentEnRoute = 'agent_en_route';
  static const String notifTypeAgentArrived = 'agent_arrived';
  static const String notifTypeDeliveryInProgress = 'delivery_in_progress';
  static const String notifTypeDeliveryCompleted = 'delivery_completed';
  static const String notifTypeNewMessage = 'new_message';
  static const String notifTypeVerificationApproved = 'verification_approved';
  static const String notifTypeVerificationRejected = 'verification_rejected';

  // Firebase Collections & Paths
  static const String usersPath = 'users';
  static const String agentsPath = 'agents';
  static const String requestsPath = 'requests';
  static const String tasksPath = 'tasks';
  static const String agentLocationsPath = 'agentLocations';
  static const String ratingsPath = 'ratings';
  static const String earningsPath = 'earnings';
  static const String chatsCollection = 'chats';
  static const String messagesCollection = 'messages';

  // Shared Preferences Keys
  static const String keyUserId = 'user_id';
  static const String keyUserRole = 'user_role';
  static const String keyUserName = 'user_name';
  static const String keyUserEmail = 'user_email';
  static const String keyUserPhone = 'user_phone';
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyFcmToken = 'fcm_token';
  static const String keyOnboardingCompleted = 'onboarding_completed';

  // Map Configuration
  static const double defaultMapZoom = 15.0;
  static const double defaultMapTilt = 0.0;
  static const double trackingMapZoom = 17.0;
  static const double nearbyAgentSearchRadius = 5000; // 5km in meters

  // Location Update Configuration
  static const int locationUpdateIntervalMs = 5000; // 5 seconds
  static const int fastestLocationUpdateIntervalMs = 3000; // 3 seconds
  static const double locationUpdateMinDistance = 10.0; // 10 meters

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Rating Configuration
  static const double minRating = 1.0;
  static const double maxRating = 5.0;
  static const int maxCommentLength = 500;

  // Image Configuration
  static const int maxImageSizeBytes = 5 * 1024 * 1024; // 5MB
  static const int imageQuality = 80;
  static const int thumbnailQuality = 60;

  // Timeouts & Delays
  static const Duration networkTimeout = Duration(seconds: 30);
  static const Duration splashDuration = Duration(seconds: 2);
  static const Duration debounceDelay = Duration(milliseconds: 500);
  static const Duration snackbarDuration = Duration(seconds: 3);

  // Validation
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 128;
  static const int phoneNumberLength = 11; // Nigerian phone numbers
  static const int ninLength = 11; // Nigerian NIN

  // Error Messages
  static const String errorGeneric = 'Something went wrong. Please try again.';
  static const String errorNetwork = 'No internet connection. Please check your network.';
  static const String errorTimeout = 'Request timeout. Please try again.';
  static const String errorUnauthorized = 'Session expired. Please login again.';
  static const String errorPermissionDenied = 'Permission denied. Please grant required permissions.';
  static const String errorLocationDisabled = 'Location services are disabled. Please enable them.';

  // Success Messages
  static const String successRequestCreated = 'Request created successfully';
  static const String successTaskCompleted = 'Task completed successfully';
  static const String successProfileUpdated = 'Profile updated successfully';
  static const String successVerificationSubmitted = 'Verification documents submitted';

  // Storage Paths
  static const String profilePhotosPath = 'profile_photos';
  static const String verificationDocsPath = 'verification_docs';
  static const String chatImagesPath = 'chat_images';

  // Regex Patterns
  static const String emailPattern = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
  static const String phonePattern = r'^0[789][01]\d{8}$'; // Nigerian phone format
  static const String ninPattern = r'^\d{11}$';

  // Default Values
  static const String defaultProfilePhoto = 'https://ui-avatars.com/api/?name=User&background=2563EB&color=fff';
  static const String defaultCurrency = '₦';
  static const String defaultCountryCode = '+234';
}
