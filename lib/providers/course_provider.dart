import 'package:flutter/material.dart';
import 'package:campus_timetable_app/services/api_service.dart';
import 'package:campus_timetable_app/models/course.dart';
// import 'package:provider/provider.dart';
// import 'package:campus_timetable_app/providers/auth_provider.dart';

class CourseProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Course> _courses = [];
  bool _isLoading = false;
  String? _error;

  List<Course> get courses => _courses;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Fetch courses
  Future<void> fetchCourses(BuildContext context) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get('courses');
      if (response is List) {
        _courses = response.map((item) => Course.fromJson(item)).toList();
      } else {
        throw Exception('Invalid response format');
      }
    } catch (error) {
      _error = 'Failed to load courses: ${error.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add a new course
  Future<void> addCourse({
    required String courseCode,
    required String courseName,
    String? department,
    String? level,
    required BuildContext context,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = {
        'course_code': courseCode,
        'course_name': courseName,
        'department': department,
        'level': level,
      };

      final response = await _apiService.post('courses', data);

      if (response['course_id'] == null) {
        throw Exception('Failed to add course: No course_id returned');
      }

      
      // ignore: use_build_context_synchronously
      await fetchCourses( context);
    } catch (error) {
      _error = 'Failed to add course: ${error.toString()}';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update an existing course
  Future<void> updateCourse({
    required int courseId,
    required String courseCode,
    required String courseName,
    String? department,
    String? level,
    required BuildContext context,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = {
        'course_code': courseCode,
        'course_name': courseName,
        'department': department,
        'level': level,
      };

      final response = await _apiService.post('courses/$courseId', data);

      if (response['status'] != 'success') {
        throw Exception('Failed to update course');
      }

      // ignore: use_build_context_synchronously
      await fetchCourses(context);
    } catch (error) {
      _error = 'Failed to update course: ${error.toString()}';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Delete a course
  Future<void> deleteCourse(int courseId, BuildContext context) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.post('courses/$courseId/delete', {});

      if (response['status'] != 'success') {
        throw Exception('Failed to delete course');
      }

      // ignore: use_build_context_synchronously
      await fetchCourses(context);
    } catch (error) {
      _error = 'Failed to delete course: ${error.toString()}';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
}
