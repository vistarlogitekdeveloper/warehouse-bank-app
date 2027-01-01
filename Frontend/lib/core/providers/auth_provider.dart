import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../services/auth_api.dart';
import '../services/auth_session.dart';
import '../services/authorized_client.dart';

class AppUser {
  final String name;
  final String email;

  /// The role as the server names it, for example `ADMIN` or `HEAD OFFICE`.
  final String role;

  const AppUser({required this.name, required this.email, required this.role});

  String get roleDisplayName => role
      .split(RegExp(r'[\s_]+'))
      // Short ones are initials (HO, BD, IT) and stay as they are.
      .map((w) => w.length <= 2 ? w : w[0].toUpperCase() + w.substring(1).toLowerCase())
      .join(' ');

  String get initials {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return 'VS';
    if (words.length == 1) return words.first.substring(0, words.first.length.clamp(0, 2)).toUpperCase();
    return (words[0][0] + words[1][0]).toUpperCase();
  }
}

class AuthProvider with ChangeNotifier {
  static const _sessionEnded = 'Your session has ended. Please sign in again.';

  final SessionStore _store = SessionStore();
  late final AuthApi _api;
  late final Future<void> _restored;

  /// The client to reach the warehouse API with: it carries the session's token.
  late final http.Client client;

  AuthSession? _session;
  int _sessionId = 0;
  bool _isRestoring = true;
  bool _isLoading = false;
  String? _errorMessage;
  List<String>? _roleChoices;

  AuthProvider({http.Client? transport}) {
    final inner = transport ?? http.Client();
    _api = AuthApi(inner);
    client = AuthorizedClient(inner, token: () => _session?.token, onRefused: _onRefused);
    _restored = _restore();
  }

  AppUser? get currentUser {
    final s = _session;
    return s == null ? null : AppUser(name: s.name, email: s.email, role: s.role);
  }

  bool get isAuthenticated => _session != null;
  bool get isRestoring => _isRestoring;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<String>? get roleChoices => _roleChoices;

  /// Changes on every sign-in and sign-out, so data loaded for one is not kept for the next.
  int get sessionId => _sessionId;

  /// Completes once a remembered session, if there is one, has been picked up.
  Future<void> restore() => _restored;

  Future<void> _restore() async {
    try {
      _session = await _store.read();
      if (_session != null) _sessionId++;
    } catch (_) {
      // Storage unavailable: start signed out.
    }
    _isRestoring = false;
    notifyListeners();
  }

  Future<bool> login({
    required String email,
    required String password,
    String? role,
    bool remember = true,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _api.signIn(email, password, role: role);
      _roleChoices = result.roleChoices;
      final session = result.session;
      if (session == null) return false;
      _session = session;
      _sessionId++;
      remember ? await _store.write(session) : await _store.clear();
      return true;
    } on SignInException catch (e) {
      _roleChoices = null;
      _errorMessage = e.message;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() => _end(null);

  void _onRefused(String refusedToken) {
    // A late answer to an older session must not end the current one.
    if (refusedToken == _session?.token) _end(_sessionEnded);
  }

  Future<void> _end(String? message) async {
    _session = null;
    _sessionId++;
    _roleChoices = null;
    _errorMessage = message;
    notifyListeners();
    await _store.clear();
  }
}
