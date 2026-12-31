import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

@immutable
class AuthUser {
  const AuthUser({
    required this.name,
    required this.email,
    required this.salt,
    required this.passwordHash,
  });

  final String name;
  final String email;
  final String salt;
  final String passwordHash;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'email': email,
        'salt': salt,
        'passwordHash': passwordHash,
      };

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      name: json['name'] as String? ?? 'Weekend Explorer',
      email: json['email'] as String? ?? '',
      salt: json['salt'] as String? ?? '',
      passwordHash: json['passwordHash'] as String? ?? '',
    );
  }
}

class AuthResult {
  const AuthResult.ok()
      : success = true,
        error = null;

  const AuthResult.fail(this.error) : success = false;

  final bool success;
  final String? error;
}

class AuthController extends ChangeNotifier {
  AuthController({AuthUser? initialUser}) : _currentUser = initialUser;

  static const String _usersKey = 'ww_auth_users_v1';
  static const String _sessionKey = 'ww_auth_session_v1';
  static const int _hashIterations = 10000;
  static const int _maxFailedAttempts = 5;
  static const Duration _lockoutDuration = Duration(seconds: 30);

  final Map<String, AuthUser> _users = <String, AuthUser>{};
  AuthUser? _currentUser;
  int _failedAttempts = 0;
  DateTime? _lockedUntil;
  bool _hydrated = false;

  AuthUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isHydrated => _hydrated;

  bool get isLockedOut =>
      _lockedUntil != null && DateTime.now().isBefore(_lockedUntil!);

  int get remainingLockSeconds {
    if (_lockedUntil == null) return 0;
    final diff = _lockedUntil!.difference(DateTime.now()).inSeconds;
    return diff > 0 ? diff : 0;
  }

  static String? validateName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter your name';
    if (trimmed.length < 2) return 'Name must be at least 2 characters';
    return null;
  }

  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter your email';
    final emailRegex = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+\.[A-Za-z]{2,}$');
    if (!emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Please enter a password';
    if (password.length < 8) {
      return 'Use at least 8 characters';
    }
    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      return 'Include at least 1 uppercase letter';
    }
    if (!RegExp(r'[a-z]').hasMatch(password)) {
      return 'Include at least 1 lowercase letter';
    }
    if (!RegExp(r'[0-9]').hasMatch(password)) {
      return 'Include at least 1 number';
    }
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=/\\[\]~`]').hasMatch(password)) {
      return 'Include at least 1 special character';
    }
    return null;
  }

  static double passwordStrength(String password) {
    if (password.isEmpty) return 0;
    var score = 0;
    if (password.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[a-z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=/\\[\]~`]').hasMatch(password)) {
      score++;
    }
    return score / 5;
  }

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawUsers = prefs.getString(_usersKey);
      if (rawUsers != null && rawUsers.isNotEmpty) {
        final decoded = jsonDecode(rawUsers);
        if (decoded is Map) {
          _users.clear();
          decoded.forEach((key, value) {
            if (value is Map) {
              _users[key.toString()] =
                  AuthUser.fromJson(Map<String, dynamic>.from(value));
            }
          });
        }
      }
      final activeEmail = prefs.getString(_sessionKey);
      if (activeEmail != null && _users.containsKey(activeEmail)) {
        _currentUser = _users[activeEmail];
      }
    } catch (_) {
      // Keep in-memory state if storage plugin is unavailable.
    } finally {
      _hydrated = true;
      notifyListeners();
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encodedUsers = _users.map(
        (key, user) => MapEntry<String, dynamic>(key, user.toJson()),
      );
      await prefs.setString(_usersKey, jsonEncode(encodedUsers));
      if (_currentUser != null) {
        await prefs.setString(_sessionKey, _currentUser!.email);
      } else {
        await prefs.remove(_sessionKey);
      }
    } catch (_) {
      // Ignore storage write errors in test environments.
    }
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (_users.containsKey(normalizedEmail)) {
      return const AuthResult.fail('An account with this email already exists.');
    }

    final salt = _generateSalt();
    final hash = _hashPassword(password, salt);
    final user = AuthUser(
      name: name.trim(),
      email: normalizedEmail,
      salt: salt,
      passwordHash: hash,
    );

    _users[normalizedEmail] = user;
    _currentUser = user;
    _failedAttempts = 0;
    _lockedUntil = null;
    notifyListeners();
    await _persist();
    return const AuthResult.ok();
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    if (isLockedOut) {
      return AuthResult.fail(
        'Too many attempts. Try again in ${remainingLockSeconds}s.',
      );
    }

    final normalizedEmail = email.trim().toLowerCase();
    final user = _users[normalizedEmail];
    if (user == null) {
      _recordFailure();
      return const AuthResult.fail('Invalid email or password.');
    }

    final candidateHash = _hashPassword(password, user.salt);
    if (!_constantTimeEquals(candidateHash, user.passwordHash)) {
      _recordFailure();
      return const AuthResult.fail('Invalid email or password.');
    }

    _failedAttempts = 0;
    _lockedUntil = null;
    _currentUser = user;
    notifyListeners();
    await _persist();
    return const AuthResult.ok();
  }

  Future<void> logout() async {
    _currentUser = null;
    notifyListeners();
    await _persist();
  }

  void _recordFailure() {
    _failedAttempts++;
    if (_failedAttempts >= _maxFailedAttempts) {
      _lockedUntil = DateTime.now().add(_lockoutDuration);
      _failedAttempts = 0;
    }
  }

  static String _generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static String _hashPassword(String password, String salt) {
    List<int> digest = utf8.encode('$salt:$password');
    for (var i = 0; i < _hashIterations; i++) {
      digest = sha256.convert(digest).bytes;
    }
    return base64UrlEncode(digest);
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
