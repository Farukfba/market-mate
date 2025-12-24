import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase_realtime_service.dart';
import '../services/fcm_service.dart';
import '../models/user_model.dart';

/// Repository for authentication operations
class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseRealtimeService _realtimeService;
  final FcmService _fcmService;

  AuthRepository({
    required FirebaseRealtimeService realtimeService,
    required FcmService fcmService,
  })  : _realtimeService = realtimeService,
        _fcmService = fcmService;

  // ==================== AUTH STATE ====================

  /// Gets current user
  User? get currentUser => _auth.currentUser;

  /// Checks if user is signed in
  bool get isSignedIn => currentUser != null;

  /// Streams auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ==================== SIGN UP ====================

  /// Signs up with email and password
  Future<UserModel> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String role,
  }) async {
    try {
      // Create user in Firebase Auth
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user == null) throw Exception('Failed to create user');

      // Update display name
      await user.updateDisplayName(name);

      // Get FCM token
      final fcmToken = await _fcmService.getToken();

      // Create user model
      final userModel = UserModel(
        userId: user.uid,
        email: email,
        name: name,
        phone: phone,
        role: role,
        profilePhotoUrl: null,
        createdAt: DateTime.now().millisecondsSinceEpoch,
        fcmToken: fcmToken,
      );

      // Save to Realtime Database
      await _realtimeService.saveUser(userModel);

      return userModel;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw Exception('Sign up failed: $e');
    }
  }

  // ==================== SIGN IN ====================

  /// Signs in with email and password
  Future<UserModel> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      // Sign in
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user == null) throw Exception('Failed to sign in');

      // Get user data from database
      final userModel = await _realtimeService.getUser(user.uid);
      if (userModel == null) {
        throw Exception('User data not found');
      }

      // Update FCM token
      final fcmToken = await _fcmService.getToken();
      if (fcmToken != null) {
        await _realtimeService.updateUserFCMToken(user.uid, fcmToken);
      }

      return userModel;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw Exception('Sign in failed: $e');
    }
  }

  // ==================== USER DATA ====================

  /// Gets current user data
  Future<UserModel?> getCurrentUserData() async {
    final user = currentUser;
    if (user == null) return null;

    return await _realtimeService.getUser(user.uid);
  }

  /// Streams current user data
  Stream<UserModel?> streamCurrentUserData() {
    final user = currentUser;
    if (user == null) return Stream.value(null);

    return _realtimeService.streamUser(user.uid);
  }

  // ==================== PASSWORD MANAGEMENT ====================

  /// Sends password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Changes password
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final user = currentUser;
      if (user == null) throw Exception('No user signed in');

      // Re-authenticate user
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);

      // Update password
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // ==================== EMAIL VERIFICATION ====================

  /// Sends email verification
  Future<void> sendEmailVerification() async {
    try {
      final user = currentUser;
      if (user == null) throw Exception('No user signed in');

      await user.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Checks if email is verified
  bool get isEmailVerified => currentUser?.emailVerified ?? false;

  /// Reloads current user
  Future<void> reloadUser() async {
    await currentUser?.reload();
  }

  // ==================== SIGN OUT ====================

  /// Signs out
  Future<void> signOut() async {
    try {
      // Delete FCM token
      await _fcmService.deleteToken();

      // Sign out
      await _auth.signOut();
    } catch (e) {
      throw Exception('Sign out failed: $e');
    }
  }

  // ==================== ACCOUNT DELETION ====================

  /// Deletes account
  Future<void> deleteAccount(String password) async {
    try {
      final user = currentUser;
      if (user == null) throw Exception('No user signed in');

      // Re-authenticate user
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: password,
      );
      await user.reauthenticateWithCredential(credential);

      // Delete user data from database
      await _realtimeService.deleteUser(user.uid);

      // Delete FCM token
      await _fcmService.deleteToken();

      // Delete Firebase Auth account
      await user.delete();
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // ==================== ERROR HANDLING ====================

  /// Handles Firebase Auth exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'The password is too weak.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'invalid-email':
        return 'The email address is invalid.';
      case 'user-not-found':
        return 'No user found with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'Email/password accounts are not enabled.';
      case 'requires-recent-login':
        return 'This operation requires recent authentication. Please sign in again.';
      default:
        return e.message ?? 'An authentication error occurred.';
    }
  }
}
