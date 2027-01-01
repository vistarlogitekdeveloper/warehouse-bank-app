import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';
import 'auth_session.dart';

class SignInException implements Exception {
  final String message;
  const SignInException(this.message);
}

/// What the server answered: a session, or the roles to choose between.
class SignInResult {
  final AuthSession? session;
  final List<String>? roleChoices;

  const SignInResult.signedIn(AuthSession this.session) : roleChoices = null;
  const SignInResult.chooseRole(List<String> this.roleChoices) : session = null;
}

/// Signs in with a Vistar account, through the Client Entry Portal's sign-in.
class AuthApi {
  final http.Client _client;

  AuthApi(this._client);

  Future<SignInResult> signIn(String email, String password, {String? role}) async {
    final http.Response response;
    try {
      response = await _client
          .post(
            Uri.parse(ApiConstants.signIn),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password, if (role != null) 'role': role}),
          )
          .timeout(const Duration(seconds: 30));
    } catch (_) {
      throw const SignInException('Cannot reach the server. Check your connection and try again.');
    }

    Map<String, dynamic> body;
    try {
      body = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      body = const {};
    }

    final data = body['data'];
    if (response.statusCode == 200 && data is Map<String, dynamic>) {
      if (data['requiresRoleSelection'] == true) {
        return SignInResult.chooseRole(List<String>.from(data['roles'] as List));
      }
      final token = data['token'];
      final user = data['user'];
      if (token is String && user is Map) {
        return SignInResult.signedIn(AuthSession(
          token: token,
          name: user['name']?.toString() ?? email,
          email: user['email']?.toString() ?? email,
          role: user['role']?.toString() ?? '',
        ));
      }
    }
    throw SignInException(body['message']?.toString() ?? 'Sign-in failed (${response.statusCode}). Try again.');
  }
}
