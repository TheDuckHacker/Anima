import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miapp/models/user.dart';
import 'package:miapp/services/api_service.dart';
import 'package:miapp/services/storage_service.dart';

class AuthState {
  final User? user;
  final bool isLoading;
  final String? error;
  final bool isAuthenticated;

  AuthState({
    this.user,
    this.isLoading = false,
    this.error,
    this.isAuthenticated = false,
  });

  AuthState copyWith({
    User? user,
    bool? isLoading,
    String? error,
    bool? isAuthenticated,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();

  AuthNotifier() : super(AuthState()) {
    // Verificar estado de autenticación al iniciar
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final token = await _storageService.getAccessToken();
    final userId = await _storageService.getUserId();
    final email = await _storageService.getUserEmail();

    if (token != null && userId != null) {
      try {
        // Intentar obtener el perfil del usuario
        final profile = await _apiService.getAuthProfile();
        final user = User.fromJson(profile);
        state = state.copyWith(isAuthenticated: true, user: user);
      } catch (e) {
        // Si falla, crear usuario básico
        state = state.copyWith(
          isAuthenticated: true,
          user: User(
            id: int.tryParse(userId) ?? 0,
            username: email ?? 'user',
            email: email,
          ),
        );
      }
    }
  }

  Future<bool> login(String username, String password) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _apiService.login(username, password);
      final userData = response['user'] as Map<String, dynamic>;
      final user = User.fromJson(userData);

      state = state.copyWith(
        user: user,
        isAuthenticated: true,
        isLoading: false,
        error: null,
      );

      return true;
    } catch (e) {
      String errorMessage = 'Error al iniciar sesión';
      if (e.toString().contains('Exception:')) {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      } else {
        errorMessage = e.toString();
      }
      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
        isAuthenticated: false,
      );
      return false;
    }
  }

  Future<bool> register({
    required String username,
    required String email,
    required String password,
    required String passwordConfirm,
    required String firstName,
    required String lastName,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _apiService.register(
        username: username,
        email: email,
        password: password,
        passwordConfirm: passwordConfirm,
        firstName: firstName,
        lastName: lastName,
      );
      final userData = response['user'] as Map<String, dynamic>;
      final user = User.fromJson(userData);

      state = state.copyWith(
        user: user,
        isAuthenticated: true,
        isLoading: false,
        error: null,
      );

      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
        isAuthenticated: false,
      );
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _apiService.logout();
    } catch (e) {
      // Continuar con el logout local aunque falle el remoto
    } finally {
      await _storageService.clearAll();
      state = AuthState();
    }
  }

  void updateUser(User updatedUser) {
    state = state.copyWith(user: updatedUser);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
