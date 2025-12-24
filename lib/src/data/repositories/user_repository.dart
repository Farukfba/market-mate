import '../services/firebase_realtime_service.dart';
import '../services/firebase_storage_service.dart';
import '../models/user_model.dart';
import 'dart:io';

/// Repository for user operations
class UserRepository {
  final FirebaseRealtimeService _realtimeService;
  final FirebaseStorageService _storageService;

  UserRepository({
    required FirebaseRealtimeService realtimeService,
    required FirebaseStorageService storageService,
  })  : _realtimeService = realtimeService,
        _storageService = storageService;

  // ==================== USER OPERATIONS ====================

  /// Gets user by ID
  Future<UserModel?> getUser(String userId) async {
    try {
      return await _realtimeService.getUser(userId);
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  /// Streams user data
  Stream<UserModel?> streamUser(String userId) {
    return _realtimeService.streamUser(userId);
  }

  /// Updates user profile
  Future<void> updateProfile({
    required String userId,
    String? name,
    String? phone,
  }) async {
    try {
      final user = await _realtimeService.getUser(userId);
      if (user == null) throw Exception('User not found');

      final updatedUser = user.copyWith(
        name: name ?? user.name,
        phone: phone ?? user.phone,
      );

      await _realtimeService.saveUser(updatedUser);
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }

  /// Updates profile photo
  Future<String> updateProfilePhoto(String userId, File photoFile) async {
    try {
      // Upload new photo
      final photoUrl = await _storageService.uploadProfilePhoto(
        userId,
        photoFile,
      );

      // Get current user
      final user = await _realtimeService.getUser(userId);
      if (user == null) throw Exception('User not found');

      // Delete old photo if exists
      if (user.profilePhotoUrl != null) {
        await _storageService.deleteProfilePhoto(user.profilePhotoUrl!);
      }

      // Update user with new photo URL
      final updatedUser = user.copyWith(profilePhotoUrl: photoUrl);
      await _realtimeService.saveUser(updatedUser);

      return photoUrl;
    } catch (e) {
      throw Exception('Failed to update profile photo: $e');
    }
  }

  /// Deletes profile photo
  Future<void> deleteProfilePhoto(String userId) async {
    try {
      final user = await _realtimeService.getUser(userId);
      if (user == null) throw Exception('User not found');

      if (user.profilePhotoUrl != null) {
        await _storageService.deleteProfilePhoto(user.profilePhotoUrl!);

        final updatedUser = user.copyWith(profilePhotoUrl: null);
        await _realtimeService.saveUser(updatedUser);
      }
    } catch (e) {
      throw Exception('Failed to delete profile photo: $e');
    }
  }

  /// Updates FCM token
  Future<void> updateFcmToken(String userId, String token) async {
    try {
      await _realtimeService.updateUserFCMToken(userId, token);
    } catch (e) {
      throw Exception('Failed to update FCM token: $e');
    }
  }

  /// Deletes user
  Future<void> deleteUser(String userId) async {
    try {
      // Get user to delete profile photo
      final user = await _realtimeService.getUser(userId);
      if (user?.profilePhotoUrl != null) {
        await _storageService.deleteProfilePhoto(user!.profilePhotoUrl!);
      }

      // Delete user data
      await _realtimeService.deleteUser(userId);
    } catch (e) {
      throw Exception('Failed to delete user: $e');
    }
  }
}
