import 'package:equatable/equatable.dart';

/// User model representing both customers and agents
class UserModel extends Equatable {
  final String userId;
  final String email;
  final String name;
  final String phone;
  final String role; // 'customer' or 'agent'
  final String? profilePhotoUrl;
  final int createdAt;
  final String? fcmToken;

  const UserModel({
    required this.userId,
    required this.email,
    required this.name,
    required this.phone,
    required this.role,
    this.profilePhotoUrl,
    required this.createdAt,
    this.fcmToken,
  });

  /// Creates a UserModel from JSON
  factory UserModel.fromJson(Map<String, dynamic> json, String userId) {
    return UserModel(
      userId: userId,
      email: json['email'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String,
      role: json['role'] as String,
      profilePhotoUrl: json['profilePhotoUrl'] as String?,
      createdAt: json['createdAt'] as int,
      fcmToken: json['fcmToken'] as String?,
    );
  }

  /// Converts UserModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'name': name,
      'phone': phone,
      'role': role,
      if (profilePhotoUrl != null) 'profilePhotoUrl': profilePhotoUrl,
      'createdAt': createdAt,
      if (fcmToken != null) 'fcmToken': fcmToken,
    };
  }

  /// Creates a copy of this UserModel with optional new values
  UserModel copyWith({
    String? userId,
    String? email,
    String? name,
    String? phone,
    String? role,
    String? profilePhotoUrl,
    int? createdAt,
    String? fcmToken,
  }) {
    return UserModel(
      userId: userId ?? this.userId,
      email: email ?? this.email,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
      createdAt: createdAt ?? this.createdAt,
      fcmToken: fcmToken ?? this.fcmToken,
    );
  }

  /// Checks if user is a customer
  bool get isCustomer => role == 'customer';

  /// Checks if user is an agent
  bool get isAgent => role == 'agent';

  @override
  List<Object?> get props => [
        userId,
        email,
        name,
        phone,
        role,
        profilePhotoUrl,
        createdAt,
        fcmToken,
      ];

  @override
  String toString() {
    return 'UserModel(userId: $userId, email: $email, name: $name, role: $role)';
  }
}
