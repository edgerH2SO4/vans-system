import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const String baseUrl = 'http://192.168.43.86:5000/api';

class AuthService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final String _authKey = 'auth_token';

  get user => null;

  Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['token'];
        if (token != null) {
          await _storage.write(key: _authKey, value: token);
          return true;
        }
        if (token != null) {
          await _storage.write(key: _authKey, value: token);
          return true;
        }
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> register(String name, String email, String password, String role) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'role': role,
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final token = data['token'];
        if (token != null) {
          await _storage.write(key: _authKey, value: token);
        }
        return true;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  Future<String?> getToken() async {
    return await _storage.read(key: _authKey);
  }

  Future<bool> isLoggedIn() async {
    return await _storage.containsKey(key: _authKey);
  }

  Future<void> logout() async {
    await _storage.delete(key: _authKey);
  }

  Future<Map<String, dynamic>?> getUserData() async {
    final token = await getToken();
    if (token == null){
      return null;
    }

    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;

      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );

      return {
        'id': payload['user_id'],
        'name': payload['name'],
        'email': payload['email'],
        'role': payload['role'],
      };
    } catch (e) {
      return null;
    }
  }

  getUserId() {}

  getCurrentUser() {}
}
