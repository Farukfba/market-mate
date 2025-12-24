import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_event.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/services/notification_service.dart';
import '../../data/service_locator.dart';

export 'auth_event.dart';

/// Authentication BLoC
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  AuthBloc({
    required AuthRepository authRepository,
  })  : _authRepository = authRepository,
        super(const AuthInitial()) {
    on<AuthSignUp>(_onSignUp);
    on<AuthSignIn>(_onSignIn);
    on<AuthSignOut>(_onSignOut);
    on<AuthCheckStatus>(_onCheckStatus);
    on<AuthSendPasswordReset>(_onSendPasswordReset);
    on<AuthChangePassword>(_onChangePassword);
    on<AuthSendEmailVerification>(_onSendEmailVerification);
    on<AuthDeleteAccount>(_onDeleteAccount);

    // Listen to auth state changes
    _authRepository.authStateChanges.listen((user) {
      add(const AuthCheckStatus());
    });
  }

  /// Handles sign up
  Future<void> _onSignUp(AuthSignUp event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      final user = await _authRepository.signUpWithEmailAndPassword(
        email: event.email,
        password: event.password,
        name: event.name,
        phone: event.phone,
        role: event.role,
      );

      // Save FCM token
      await NotificationService().saveFCMToken(
        user.userId,
        ServiceLocator().realtimeService,
      );

      emit(AuthAuthenticated(user));
    } catch (e) {
      emit(AuthError(e.toString()));
      emit(const AuthUnauthenticated());
    }
  }

  /// Handles sign in
  Future<void> _onSignIn(AuthSignIn event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      final user = await _authRepository.signInWithEmailAndPassword(
        email: event.email,
        password: event.password,
      );

      // Save FCM token
      await NotificationService().saveFCMToken(
        user.userId,
        ServiceLocator().realtimeService,
      );

      emit(AuthAuthenticated(user));
    } catch (e) {
      emit(AuthError(e.toString()));
      emit(const AuthUnauthenticated());
    }
  }

  /// Handles sign out
  Future<void> _onSignOut(AuthSignOut event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      await _authRepository.signOut();
      emit(const AuthUnauthenticated());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  /// Checks auth status
  Future<void> _onCheckStatus(
      AuthCheckStatus event, Emitter<AuthState> emit) async {
    try {
      if (_authRepository.isSignedIn) {
        await _loadUserData(emit);
      } else {
        emit(const AuthUnauthenticated());
      }
    } catch (e) {
      emit(const AuthUnauthenticated());
    }
  }

  /// Sends password reset email
  Future<void> _onSendPasswordReset(
      AuthSendPasswordReset event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      await _authRepository.sendPasswordResetEmail(event.email);
      emit(const AuthPasswordResetSent());
      emit(const AuthUnauthenticated());
    } catch (e) {
      emit(AuthError(e.toString()));
      emit(const AuthUnauthenticated());
    }
  }

  /// Changes password
  Future<void> _onChangePassword(
      AuthChangePassword event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      await _authRepository.changePassword(
        currentPassword: event.currentPassword,
        newPassword: event.newPassword,
      );
      emit(const AuthPasswordChanged());

      // Reload user data
      await _loadUserData(emit);
    } catch (e) {
      emit(AuthError(e.toString()));
      await _loadUserData(emit);
    }
  }

  /// Sends email verification
  Future<void> _onSendEmailVerification(
      AuthSendEmailVerification event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      await _authRepository.sendEmailVerification();
      emit(const AuthEmailVerificationSent());

      // Reload user data
      await _loadUserData(emit);
    } catch (e) {
      emit(AuthError(e.toString()));
      await _loadUserData(emit);
    }
  }

  /// Deletes account
  Future<void> _onDeleteAccount(
      AuthDeleteAccount event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      await _authRepository.deleteAccount(event.password);
      emit(const AuthAccountDeleted());
      emit(const AuthUnauthenticated());
    } catch (e) {
      emit(AuthError(e.toString()));
      await _loadUserData(emit);
    }
  }

  /// Loads current user data
  Future<void> _loadUserData(Emitter<AuthState> emit) async {
    try {
      final user = await _authRepository.getCurrentUserData();
      if (user != null) {
        // Save FCM token when loading user data
        await NotificationService().saveFCMToken(
          user.userId,
          ServiceLocator().realtimeService,
        );
        emit(AuthAuthenticated(user));
      } else {
        emit(const AuthUnauthenticated());
      }
    } catch (e) {
      emit(const AuthUnauthenticated());
    }
  }

  /// Gets current user
  Future<AuthState> getCurrentUser() async {
    final user = await _authRepository.getCurrentUserData();
    if (user != null) {
      return AuthAuthenticated(user);
    }
    return const AuthUnauthenticated();
  }
}
