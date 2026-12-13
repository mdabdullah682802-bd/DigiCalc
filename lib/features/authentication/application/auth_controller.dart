import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_providers.dart';
import '../../../core/utils/result.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/repositories/auth_repository.dart';

enum AuthStatus { initializing, authenticated, unauthenticated }

class AuthState {
  const AuthState({
    required this.status,
    this.user,
    this.isBusy = false,
    this.errorMessage,
  });

  const AuthState.initializing() : this(status: AuthStatus.initializing);

  final AuthStatus status;
  final UserProfile? user;
  final bool isBusy;
  final String? errorMessage;

  AuthState copyWith({
    AuthStatus? status,
    UserProfile? user,
    bool clearUser = false,
    bool? isBusy,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      isBusy: isBusy ?? this.isBusy,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(ref.watch(authRepositoryProvider));
});

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._repository) : super(const AuthState.initializing()) {
    restoreSession();
  }

  final AuthRepository _repository;

  Future<void> restoreSession() async {
    final result = await _repository.restoreSession();
    switch (result) {
      case Success(:final data):
        if (data != null) {
          state = AuthState(status: AuthStatus.authenticated, user: data);
        } else {
          state = const AuthState(status: AuthStatus.unauthenticated);
        }
      case Failure(:final message):
        state = AuthState(
          status: AuthStatus.unauthenticated,
          errorMessage: message,
        );
    }
  }

  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isBusy: true, clearError: true);
    final result = await _repository.signInWithEmail(
      email: email,
      password: password,
    );
    switch (result) {
      case Success(:final data):
        state = AuthState(status: AuthStatus.authenticated, user: data);
        return true;
      case Failure(:final message):
        state = state.copyWith(isBusy: false, errorMessage: message);
        return false;
    }
  }

  Future<bool> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isBusy: true, clearError: true);
    final result = await _repository.registerWithEmail(
      fullName: fullName,
      email: email,
      password: password,
    );
    switch (result) {
      case Success(:final data):
        state = AuthState(status: AuthStatus.authenticated, user: data);
        return true;
      case Failure(:final message):
        state = state.copyWith(isBusy: false, errorMessage: message);
        return false;
    }
  }

  Future<bool> signInDemoMode() async {
    state = state.copyWith(isBusy: true, clearError: true);
    final result = await _repository.signInDemoUser();
    switch (result) {
      case Success(:final data):
        state = AuthState(status: AuthStatus.authenticated, user: data);
        return true;
      case Failure(:final message):
        state = state.copyWith(isBusy: false, errorMessage: message);
        return false;
    }
  }

  Future<Result<void>> sendPasswordReset(String email) {
    return _repository.sendPasswordReset(email);
  }

  Future<Result<void>> sendEmailVerification() {
    return _repository.sendEmailVerification();
  }

  Future<void> signOut() async {
    state = state.copyWith(isBusy: true, clearError: true);
    await _repository.signOut();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<Result<void>> deleteAccount() async {
    final userId = state.user?.id;
    if (userId == null) {
      return const Failure('No active user to delete.');
    }
    state = state.copyWith(isBusy: true, clearError: true);
    final result = await _repository.deleteAccount(userId);
    switch (result) {
      case Success():
        state = const AuthState(status: AuthStatus.unauthenticated);
        return result;
      case Failure(:final message):
        state = state.copyWith(isBusy: false, errorMessage: message);
        return result;
    }
  }

  void clearError() {
    if (state.errorMessage != null) {
      state = state.copyWith(clearError: true);
    }
  }
}
