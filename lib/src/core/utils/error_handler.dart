import 'package:firebase_auth/firebase_auth.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

/// Custom exception classes for better error handling
class AppException implements Exception {
  final String message;
  final String? code;

  AppException(this.message, {this.code});

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  NetworkException([String message = 'No internet connection'])
      : super(message, code: 'network_error');
}

class ServerException extends AppException {
  ServerException([String message = 'Server error occurred'])
      : super(message, code: 'server_error');
}

class AuthenticationException extends AppException {
  AuthenticationException([String message = 'Authentication failed'])
      : super(message, code: 'auth_error');
}

class ValidationException extends AppException {
  ValidationException([String message = 'Validation failed'])
      : super(message, code: 'validation_error');
}

class NotFoundException extends AppException {
  NotFoundException([String message = 'Resource not found'])
      : super(message, code: 'not_found');
}

class PermissionException extends AppException {
  PermissionException([String message = 'Permission denied'])
      : super(message, code: 'permission_denied');
}

class LocationException extends AppException {
  LocationException([String message = 'Location services unavailable'])
      : super(message, code: 'location_error');
}

/// Error handler utility
class ErrorHandler {
  ErrorHandler._();

  /// Converts various error types to user-friendly messages
  static String getErrorMessage(dynamic error) {
    if (error is AppException) {
      return error.message;
    }

    if (error is FirebaseAuthException) {
      return _handleFirebaseAuthError(error);
    }

    if (error is FirebaseException) {
      return _handleFirebaseError(error);
    }

    if (error is DioException) {
      return _handleDioError(error);
    }

    // Generic error
    return 'An unexpected error occurred. Please try again.';
  }

  /// Handles Firebase Auth errors
  static String _handleFirebaseAuthError(FirebaseAuthException error) {
    switch (error.code) {
      case 'user-not-found':
        return 'No user found with this email address.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'invalid-email':
        return 'Invalid email address format.';
      case 'weak-password':
        return 'Password is too weak. Please use a stronger password.';
      case 'operation-not-allowed':
        return 'This operation is not allowed. Please contact support.';
      case 'user-disabled':
        return 'This account has been disabled. Contact support.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      case 'invalid-credential':
        return 'Invalid credentials. Please check and try again.';
      case 'account-exists-with-different-credential':
        return 'An account exists with this email but different sign-in method.';
      case 'requires-recent-login':
        return 'This operation requires recent authentication. Please login again.';
      default:
        return error.message ?? 'Authentication failed. Please try again.';
    }
  }

  /// Handles Firebase errors (Realtime Database, Firestore, Storage)
  static String _handleFirebaseError(FirebaseException error) {
    switch (error.code) {
      case 'permission-denied':
        return 'You don\'t have permission to perform this action.';
      case 'unavailable':
        return 'Service is currently unavailable. Please try again later.';
      case 'not-found':
        return 'Requested resource not found.';
      case 'already-exists':
        return 'Resource already exists.';
      case 'resource-exhausted':
        return 'Service quota exceeded. Please try again later.';
      case 'failed-precondition':
        return 'Operation failed. Please check your data and try again.';
      case 'aborted':
        return 'Operation was aborted. Please try again.';
      case 'out-of-range':
        return 'Invalid operation range.';
      case 'unimplemented':
        return 'This feature is not yet available.';
      case 'internal':
        return 'Internal server error. Please try again.';
      case 'deadline-exceeded':
        return 'Request timeout. Please try again.';
      case 'cancelled':
        return 'Operation was cancelled.';
      default:
        return error.message ?? 'An error occurred. Please try again.';
    }
  }

  /// Handles Dio HTTP errors
  static String _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timeout. Please check your internet connection.';
      case DioExceptionType.sendTimeout:
        return 'Request timeout. Please try again.';
      case DioExceptionType.receiveTimeout:
        return 'Server response timeout. Please try again.';
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode != null) {
          return _handleHttpStatusCode(statusCode);
        }
        return 'Server error. Please try again.';
      case DioExceptionType.cancel:
        return 'Request was cancelled.';
      case DioExceptionType.connectionError:
        return 'No internet connection. Please check your network.';
      case DioExceptionType.badCertificate:
        return 'Security certificate error.';
      case DioExceptionType.unknown:
        return 'Network error. Please check your connection and try again.';
    }
  }

  /// Handles HTTP status codes
  static String _handleHttpStatusCode(int statusCode) {
    switch (statusCode) {
      case 400:
        return 'Bad request. Please check your input.';
      case 401:
        return 'Unauthorized. Please login again.';
      case 403:
        return 'Access forbidden. You don\'t have permission.';
      case 404:
        return 'Resource not found.';
      case 408:
        return 'Request timeout. Please try again.';
      case 429:
        return 'Too many requests. Please try again later.';
      case 500:
        return 'Internal server error. Please try again.';
      case 502:
        return 'Bad gateway. Please try again.';
      case 503:
        return 'Service unavailable. Please try again later.';
      case 504:
        return 'Gateway timeout. Please try again.';
      default:
        return 'Server error (Code: $statusCode). Please try again.';
    }
  }

  /// Logs error for debugging (in debug mode only)
  static void logError(dynamic error, StackTrace? stackTrace) {
    // In production, you could send this to a crash reporting service
    // like Firebase Crashlytics or Sentry
    debugPrint('❌ Error: $error');
    if (stackTrace != null) {
      debugPrint('Stack trace: $stackTrace');
    }
  }

  /// Show error dialog with retry option
  static Future<bool?> showErrorDialog(
    BuildContext context,
    String message, {
    String title = 'Error',
    bool showRetry = false,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red),
            const SizedBox(width: 8),
            Text(title),
          ],
        ),
        content: Text(message),
        actions: [
          if (showRetry)
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Retry'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(showRetry ? 'Cancel' : 'OK'),
          ),
        ],
      ),
    );
  }

  /// Show error snackbar
  static void showErrorSnackBar(BuildContext context, String message) {
    if (!context.mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Dismiss',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  /// Show success snackbar
  static void showSuccessSnackBar(BuildContext context, String message) {
    if (!context.mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Execute async operation with automatic error handling
  static Future<T?> handleAsyncError<T>(
    BuildContext context,
    Future<T> Function() operation, {
    String? errorMessage,
    bool showDialog = false,
    bool showSnackBar = true,
  }) async {
    try {
      return await operation();
    } catch (error, stackTrace) {
      logError(error, stackTrace);
      final message = errorMessage ?? getErrorMessage(error);
      
      if (context.mounted) {
        if (showDialog) {
          await showErrorDialog(context, message);
        } else if (showSnackBar) {
          showErrorSnackBar(context, message);
        }
      }
      return null;
    }
  }

  /// Retry mechanism with exponential backoff
  static Future<T?> retryOperation<T>(
    Future<T> Function() operation, {
    int maxAttempts = 3,
    Duration initialDelay = const Duration(seconds: 1),
    double backoffMultiplier = 2.0,
  }) async {
    int attempt = 0;
    Duration delay = initialDelay;
    
    while (attempt < maxAttempts) {
      try {
        return await operation();
      } catch (error, stackTrace) {
        attempt++;
        
        if (attempt >= maxAttempts) {
          logError(error, stackTrace);
          rethrow;
        }
        
        debugPrint('Retry attempt $attempt/$maxAttempts after ${delay.inSeconds}s');
        await Future.delayed(delay);
        delay = Duration(milliseconds: (delay.inMilliseconds * backoffMultiplier).round());
      }
    }
    
    return null;
  }
}
