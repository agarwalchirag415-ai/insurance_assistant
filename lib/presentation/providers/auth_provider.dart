import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/auth_service.dart';

final authServiceProvider = Provider<AuthService>((_) {
  throw UnimplementedError('Override in main()');
});

class AuthState {
  final AuthUser? user;
  final bool loading;
  const AuthState({this.user, this.loading = false});

  bool get isLoggedIn => user != null;
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _service;
  AuthNotifier(this._service)
      : super(AuthState(user: _service.currentUser()));

  Future<AuthResult> register({
    required String name,
    required String email,
    required String agency,
    required String password,
  }) async {
    state = const AuthState(loading: true);
    final r = await _service.register(
      name: name,
      email: email,
      agency: agency,
      password: password,
    );
    state = AuthState(user: _service.currentUser());
    return r;
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    state = const AuthState(loading: true);
    final r = await _service.login(email: email, password: password);
    state = AuthState(user: _service.currentUser());
    return r;
  }

  Future<void> logout() async {
    await _service.logout();
    state = const AuthState();
  }
}

final authProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(authServiceProvider));
});
