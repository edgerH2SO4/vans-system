import 'dart:convert';
import 'package:campus_timetable_app/models/timetable.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  static const String baseUrl = 'http://192.168.43.86:5000/api';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final String _authKey = 'auth_token';

  // Helper method to get headers with auth token
  Future<Map<String, String>> _getHeaders() async {
    final token = await _storage.read(key: _authKey);
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Store authentication token
  Future<void> storeToken(String token) async {
    await _storage.write(key: _authKey, value: token);
  }

  // Remove authentication token (logout)
  Future<void> removeToken() async {
    await _storage.delete(key: _authKey);
  }

  // Check if user is authenticated
  Future<bool> isAuthenticated() async {
    return await _storage.containsKey(key: _authKey);
  }

  // Get current token
  Future<String?> getToken() async {
    return await _storage.read(key: _authKey);
  }

  // Enhanced GET request with auth support
  Future<dynamic> get(String endpoint, {String? token}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$endpoint'),
        headers: await _getHeaders(),
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('GET request failed: $e');
    }
  }

  // Enhanced POST request with auth support
  Future<dynamic> post(String endpoint, dynamic data, {String? token}) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/$endpoint'),
        headers: await _getHeaders(),
        body: json.encode(data),
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('POST request failed: $e');
    }
  }

  // Unified response handler
  dynamic _handleResponse(http.Response response) {
    final statusCode = response.statusCode;
    final responseBody = response.body;
    if (statusCode == 200 || statusCode == 201) {
      return json.decode(responseBody);
    } else if (statusCode == 401) {
      // Unauthorized access, remove token
      removeToken();
      throw Exception('Unauthorized access - Please login again');
    } else {
      // Try to parse error message from response
      try {
        final errorData = json.decode(responseBody);
        throw Exception(errorData['message'] ?? 'Failed to load data: $statusCode');
      } catch (_) {
        throw Exception('Failed to load data: $statusCode');
      }
    }
  }

  // Specialized auth methods
  Future<dynamic> login(String email, String password) async {
    final response = await post(
      'auth/login',
      {'email': email, 'password': password},
    );
    
    if (response['token'] != null) {
      await storeToken(response['token']);
    }
    
    return response;
  }
  Future<dynamic> bookVenueToTimetable(TimetableEntry timetable, {
  required int courseId,
  required int venueId,
  required String dayOfWeek,
  required String startTime,
  required String endTime,
  String status = 'Scheduled',
}) async {
  try {
    final data = {
      'course_id': courseId,
      'venue_id': venueId,
      'day_of_week': dayOfWeek,
      'start_time': startTime,
      'end_time': endTime,
      'status': status,
    };
    
    return await post('timetable', data);
  } catch (e) {
    throw Exception('Failed to book venue: $e');
  }
}
// DELETE request with auth support
Future<dynamic> delete(String endpoint) async {
  try {
    final response = await http.delete(
      Uri.parse('$baseUrl/$endpoint'),
      headers: await _getHeaders(),
    );
    return _handleResponse(response);
  } catch (e) {
    throw Exception('DELETE request failed: $e');
  }
}


  Future<dynamic> register(String name, String email, String password, String role) async {
    final response = await post(
      'auth/register',
      {
        'name': name,
        'email': email,
        'password': password,
        'role': role,
      },
    );
    
    if (response['token'] != null) {
      await storeToken(response['token']);
    }
    
    return response;
  }
  

  Future<dynamic> getUserProfile() async {
    return await get('/auth/me');
  }

  Future<List<Map<String, dynamic>>> getTodayPeriodsForCurrentUser(int userId) async {
  try {
    
    final today = DateTime.now().weekday;
    final dayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    final currentDay = dayNames[today - 1];

    final response = await get('timetable/lecturer/$userId?day=$currentDay');
    
    if (response is List) {
      return List<Map<String, dynamic>>.from(response);
    } else {
      throw Exception('Invalid response format for periods');
    }
  } catch (e) {
    throw Exception('Failed to load today\'s periods: $e');
  }
}

Future<void> markPeriodAsUnattended(int timetableId) async {
  try {
    await post('timetable/$timetableId/mark-unattended', {});
  } catch (e) {
    throw Exception('Failed to mark period as unattended: $e');
  }
}
}

