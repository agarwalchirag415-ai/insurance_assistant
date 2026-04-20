import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthUser {
  final String name;
  final String email;
  final String agency;

  const AuthUser({
    required this.name,
    required this.email,
    required this.agency,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'agency': agency,
      };

  factory AuthUser.fromJson(Map<String, dynamic> j) => AuthUser(
        name: j['name'] as String? ?? '',
        email: j['email'] as String? ?? '',
        agency: j['agency'] as String? ?? '',
      );
}

class AuthResult {
  final bool ok;
  final String? error;
  const AuthResult.success() : ok = true, error = null;
  const AuthResult.failure(this.error) : ok = false;
}

class AuthService {
  static const _kUsersKey = 'auth_users_v1';
  static const _kSessionKey = 'auth_session_email_v1';

  final SharedPreferences _prefs;
  AuthService(this._prefs);

  Map<String, dynamic> _users() {
    final raw = _prefs.getString(_kUsersKey);
    if (raw == null) return {};
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> _saveUsers(Map<String, dynamic> users) =>
      _prefs.setString(_kUsersKey, jsonEncode(users));

  String _hash(String password, String salt) {
    final bytes = utf8.encode('$salt::$password');
    return sha256.convert(bytes).toString();
  }

  String _newSalt() {
    final r = Random.secure();
    final bytes = List<int>.generate(16, (_) => r.nextInt(256));
    return base64Url.encode(bytes);
  }

  bool get isLoggedIn => _prefs.getString(_kSessionKey) != null;

  AuthUser? currentUser() {
    final email = _prefs.getString(_kSessionKey);
    if (email == null) return null;
    final users = _users();
    final entry = users[email.toLowerCase()];
    if (entry == null) return null;
    return AuthUser.fromJson(entry as Map<String, dynamic>);
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String agency,
    required String password,
  }) async {
    final e = email.trim().toLowerCase();
    if (name.trim().isEmpty) return const AuthResult.failure('Enter your name');
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e)) {
      return const AuthResult.failure('Enter a valid email');
    }
    if (password.length < 6) {
      return const AuthResult.failure('Password must be at least 6 characters');
    }
    final users = _users();
    if (users.containsKey(e)) {
      return const AuthResult.failure('An account with this email already exists');
    }
    final salt = _newSalt();
    users[e] = {
      'name': name.trim(),
      'email': e,
      'agency': agency.trim(),
      'salt': salt,
      'hash': _hash(password, salt),
      'createdAt': DateTime.now().toIso8601String(),
    };
    await _saveUsers(users);
    await _prefs.setString(_kSessionKey, e);
    return const AuthResult.success();
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final e = email.trim().toLowerCase();
    final users = _users();
    final entry = users[e] as Map<String, dynamic>?;
    if (entry == null) {
      return const AuthResult.failure('No account found for this email');
    }
    final salt = entry['salt'] as String? ?? '';
    final stored = entry['hash'] as String? ?? '';
    if (_hash(password, salt) != stored) {
      return const AuthResult.failure('Incorrect password');
    }
    await _prefs.setString(_kSessionKey, e);
    return const AuthResult.success();
  }

  Future<void> logout() => _prefs.remove(_kSessionKey);

  bool get hasAnyAccount => _users().isNotEmpty;
}
