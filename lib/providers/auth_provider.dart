import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:out_ai_dea/services/api_client.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

class AuthState {
  final bool isLoggedIn;
  final String? userId;
  final String? token;
  final bool isLoading;
  final String? error;

  const AuthState({
    this.isLoggedIn = false,
    this.userId,
    this.token,
    this.isLoading = false,
    this.error,
  });

  String get displayId {
    if (userId == null || userId!.isEmpty) return '';
    return userId!.length > 14 ? '${userId!.substring(0, 14)}..' : userId!;
  }

  AuthState copyWith({
    bool? isLoggedIn,
    String? userId,
    String? token,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      userId: userId ?? this.userId,
      token: token ?? this.token,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._read) : super(const AuthState());

  final Ref _read;

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final api = _read.read(apiClientProvider);
      final result = await api.login(email, password);
      api.setToken(result.token);
      state = state.copyWith(
        isLoading: false,
        isLoggedIn: true,
        userId: email,
        token: result.token,
        error: null,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isLoggedIn: false,
        token: null,
        error: '로그인 실패: $e',
      );
      return false;
    }
  }

  Future<bool> signup({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final api = _read.read(apiClientProvider);
      await api.signup(email, password);
      state = state.copyWith(isLoading: false, error: null);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: '회원가입 실패: $e');
      return false;
    }
  }

  void logout() {
    _read.read(apiClientProvider).setToken(null);
    state = const AuthState();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref);
});
