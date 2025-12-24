import 'package:equatable/equatable.dart';

/// Admin user model with elevated permissions
class AdminUserModel extends Equatable {
  final String adminId;
  final String userId;
  final String email;
  final String name;
  final String role; // 'super_admin', 'admin', 'moderator'
  final List<String> permissions;
  final bool isActive;
  final int createdAt;
  final int? lastLoginAt;

  const AdminUserModel({
    required this.adminId,
    required this.userId,
    required this.email,
    required this.name,
    required this.role,
    required this.permissions,
    required this.isActive,
    required this.createdAt,
    this.lastLoginAt,
  });

  /// Creates an AdminUserModel from JSON
  factory AdminUserModel.fromJson(Map<String, dynamic> json, String adminId) {
    return AdminUserModel(
      adminId: adminId,
      userId: json['userId'] as String? ?? '',
      email: json['email'] as String? ?? '',
      name: json['name'] as String? ?? '',
      role: json['role'] as String? ?? 'moderator',
      permissions:
          (json['permissions'] as List<dynamic>?)?.cast<String>() ?? [],
      isActive: json['isActive'] as bool? ?? true,
      createdAt:
          json['createdAt'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      lastLoginAt: json['lastLoginAt'] as int?,
    );
  }

  /// Converts AdminUserModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'email': email,
      'name': name,
      'role': role,
      'permissions': permissions,
      'isActive': isActive,
      'createdAt': createdAt,
      if (lastLoginAt != null) 'lastLoginAt': lastLoginAt,
    };
  }

  /// Creates a copy with optional new values
  AdminUserModel copyWith({
    String? adminId,
    String? userId,
    String? email,
    String? name,
    String? role,
    List<String>? permissions,
    bool? isActive,
    int? createdAt,
    int? lastLoginAt,
  }) {
    return AdminUserModel(
      adminId: adminId ?? this.adminId,
      userId: userId ?? this.userId,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
      permissions: permissions ?? this.permissions,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }

  /// Check if admin has specific permission
  bool hasPermission(String permission) {
    return permissions.contains(permission) || role == 'super_admin';
  }

  /// Check if admin is super admin
  bool get isSuperAdmin => role == 'super_admin';

  /// Check if admin is moderator
  bool get isModerator => role == 'moderator';

  @override
  List<Object?> get props => [
        adminId,
        userId,
        email,
        name,
        role,
        permissions,
        isActive,
        createdAt,
        lastLoginAt,
      ];

  @override
  String toString() {
    return 'AdminUserModel(adminId: $adminId, role: $role, email: $email)';
  }
}

/// Admin permissions constants
class AdminPermissions {
  static const String verifyAgents = 'verify_agents';
  static const String manageUsers = 'manage_users';
  static const String manageRequests = 'manage_requests';
  static const String viewAnalytics = 'view_analytics';
  static const String managePayout = 'manage_payout';
  static const String systemSettings = 'system_settings';
  static const String viewLogs = 'view_logs';
  static const String sendNotifications = 'send_notifications';

  static List<String> get allPermissions => [
        verifyAgents,
        manageUsers,
        manageRequests,
        viewAnalytics,
        managePayout,
        systemSettings,
        viewLogs,
        sendNotifications,
      ];

  static List<String> get moderatorPermissions => [
        verifyAgents,
        manageRequests,
        viewAnalytics,
      ];

  static List<String> get adminPermissions => [
        verifyAgents,
        manageUsers,
        manageRequests,
        viewAnalytics,
        managePayout,
        sendNotifications,
        viewLogs,
      ];
}
