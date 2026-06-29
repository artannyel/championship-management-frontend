import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../data/datasources/auth_local_data_source.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';

// Sealed class for AuthState matching spec requirements
sealed class AuthState {
  const AuthState();

  T maybeWhen<T>({
    T Function(User user)? authenticated,
    T Function()? unauthenticated,
    T Function()? loading,
    T Function(String message)? error,
    required T Function() orElse,
  }) {
    final self = this;
    if (self is AuthAuthenticated && authenticated != null) {
      return authenticated(self.user);
    }
    if (self is AuthUnauthenticated && unauthenticated != null) {
      return unauthenticated();
    }
    if (self is AuthLoading && loading != null) {
      return loading();
    }
    if (self is AuthErrorState && error != null) {
      return error(self.message);
    }
    return orElse();
  }
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  final User user;
  const AuthAuthenticated(this.user);
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthErrorState extends AuthState {
  final String message;
  const AuthErrorState(this.message);
}


// Modern Riverpod Notifier implementation
class AuthStateNotifier extends Notifier<AuthState> {
  late final AuthRepository _repository;

  @override
  AuthState build() {
    _repository = ref.watch(authRepositoryProvider);
    // Defer execution of checkAuth safely checking mounted state
    Future.microtask(() {
      if (ref.mounted) {
        checkAuth();
      }
    });
    return const AuthInitial();
  }

  Future<void> checkAuth() async {
    if (!ref.mounted) return;
    state = const AuthLoading();
    try {
      final user = await _repository.getCachedUser();
      final token = await _repository.getCachedToken();
      if (!ref.mounted) return;
      if (user != null && token != null) {
        state = AuthAuthenticated(user);
      } else {
        state = const AuthUnauthenticated();
      }
    } catch (e) {
      if (ref.mounted) {
        state = const AuthUnauthenticated();
      }
    }
  }

  Future<void> login({required String email, required String password}) async {
    if (!ref.mounted) return;
    state = const AuthLoading();
    try {
      final user = await _repository.login(email: email, password: password);
      if (!ref.mounted) return;
      state = AuthAuthenticated(user);
    } on DioException catch (e) {
      if (!ref.mounted) return;
      final message = _getDioErrorMessage(e);
      state = AuthErrorState(message);
    } catch (e) {
      if (!ref.mounted) return;
      state = AuthErrorState(e.toString());
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String username,
    required String birthDate,
    required String password,
    required String passwordConfirmation,
    required String role,
    String? profilePhotoPath,
  }) async {
    if (!ref.mounted) return;
    state = const AuthLoading();
    try {
      final user = await _repository.register(
        name: name,
        email: email,
        username: username,
        birthDate: birthDate,
        password: password,
        passwordConfirmation: passwordConfirmation,
        role: role,
        profilePhotoPath: profilePhotoPath,
      );
      if (!ref.mounted) return;
      state = AuthAuthenticated(user);
    } on DioException catch (e) {
      if (!ref.mounted) return;
      final message = _getDioErrorMessage(e);
      state = AuthErrorState(message);
    } catch (e) {
      if (!ref.mounted) return;
      state = AuthErrorState(e.toString());
    }
  }

  Future<void> logout() async {
    if (!ref.mounted) return;
    state = const AuthLoading();
    try {
      await _repository.logout();
    } catch (_) {
      // Even if API logout fails, we clear state and delete local session
    } finally {
      if (ref.mounted) {
        state = const AuthUnauthenticated();
      }
    }
  }

  String _getDioErrorMessage(DioException e) {
    if (e.response != null && e.response?.data != null) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) {
        if (data.containsKey('message')) {
          return data['message'] as String;
        }
        if (data.containsKey('errors')) {
          final errors = data['errors'];
          if (errors is Map<String, dynamic>) {
            return errors.values.map((v) => (v as List).join('\n')).join('\n');
          }
        }
      }
    }
    return e.message ?? 'An unexpected network error occurred';
  }
}

final authStateProvider = NotifierProvider<AuthStateNotifier, AuthState>(
  AuthStateNotifier.new,
);
