import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';

/// Adds the signed-in user's token to Warehouse Bank requests, and reports
/// when the server refuses it. Requests anywhere else are passed on untouched.
class AuthorizedClient extends http.BaseClient {
  final http.Client _inner;
  final String? Function() token;
  final void Function(String refusedToken) onRefused;

  AuthorizedClient(this._inner, {required this.token, required this.onRefused});

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final sent = token();
    if (sent == null || !request.url.toString().startsWith('${ApiConstants.baseUrl}/')) {
      return _inner.send(request);
    }
    request.headers['authorization'] = 'Bearer $sent';
    final response = await _inner.send(request);
    if (response.statusCode == 401) onRefused(sent);
    return response;
  }
}
