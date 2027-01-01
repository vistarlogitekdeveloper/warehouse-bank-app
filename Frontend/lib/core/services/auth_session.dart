import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// A signed-in Vistar account: the token the server issued, and who it is for.
class AuthSession {
  final String token;
  final String name;
  final String email;
  final String role;

  const AuthSession({
    required this.token,
    required this.name,
    required this.email,
    required this.role,
  });

  /// By the token's own expiry. A token that cannot be read counts as expired.
  bool get isExpired {
    try {
      final payload = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(token.split('.')[1]))));
      final expiresAt = (payload['exp'] as num) * 1000;
      return DateTime.now().millisecondsSinceEpoch >= expiresAt;
    } catch (_) {
      return true;
    }
  }

  Map<String, dynamic> toJson() => {'token': token, 'name': name, 'email': email, 'role': role};

  factory AuthSession.fromJson(Map<String, dynamic> json) => AuthSession(
        token: json['token'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        role: json['role'] as String,
      );
}

/// Keeps the session between starts, for people who tick "Remember session".
class SessionStore {
  static const _key = 'vistar_session';

  Future<AuthSession?> read() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved == null) return null;
    try {
      final session = AuthSession.fromJson(jsonDecode(saved) as Map<String, dynamic>);
      if (!session.isExpired) return session;
    } catch (_) {
      // Unreadable: treated the same as expired.
    }
    await prefs.remove(_key);
    return null;
  }

  Future<void> write(AuthSession session) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(session.toJson()));
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
