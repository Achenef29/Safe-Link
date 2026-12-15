import 'dart:convert';

import 'package:http/http.dart' as http;

class AuthApi {
  AuthApi._();

  static const String baseUrl = 'http://10.139.63.145:8000';
  static http.Client client = http.Client();

  static String? accessToken;
  static String? refreshToken;

  static Future<void> register({
    required String email,
    required String displayName,
  }) async {
    await _post('/auth/otp/register', {
      'email': email,
      'display_name': displayName,
    });
  }

  static Future<void> requestCode(String email) async {
    await _post('/auth/otp/request', {
      'email': email,
    });
  }

  static Future<Map<String, dynamic>> verifyCode({
    required String email,
    required String code,
  }) async {
    final result = await _post('/auth/otp/verify', {
      'email': email,
      'code': code,
    });

    final session = result['session'];

    if (session is! Map<String, dynamic> ||
        session['access_token'] is! String ||
        session['refresh_token'] is! String) {
      throw Exception('The server returned an invalid login session.');
    }

    accessToken = session['access_token'] as String;
    refreshToken = session['refresh_token'] as String;

    final user = result['user'];

    if (user is! Map<String, dynamic>) {
      signOut();
      throw Exception('The server did not return your user profile.');
    }

    return user;
  }

  static Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    late http.Response response;

    try {
      response = await client.post(
        Uri.parse('$baseUrl$path'),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 20));
    } catch (_) {
      throw Exception(
        'Cannot connect to SAFE-LINK. Check that the backend is running '
        'and that your device can reach $baseUrl.',
      );
    }

    Map<String, dynamic> data = {};

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        data = decoded;
      }
    } catch (_) {
      // Use the generic error below if the response is not JSON.
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final detail = data['detail'];

      throw Exception(
        detail is String
            ? detail
            : 'Request failed (${response.statusCode}). Please try again.',
      );
    }

    return data;
  }

  static void signOut() {
    accessToken = null;
    refreshToken = null;
  }
}
