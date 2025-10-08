import 'package:campus_timetable_app/models/timetable.dart';
import 'package:campus_timetable_app/models/venue.dart';
import 'package:campus_timetable_app/services/api_service.dart';
import 'package:flutter/material.dart';

class TimetableProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<TimetableEntry> _timetable = [];
  List<Map<String, dynamic>> _courses = [];
  List<Map<String, dynamic>> _venues = [];

  bool _isLoading = false;
  String? _error;

  List<TimetableEntry> get timetable => _timetable;
  List<Map<String, dynamic>> get courses => _courses;
  List<Map<String, dynamic>> get venues => _venues;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  BuildContext? get context => null;

  // --- Private Helpers ---

  void _clearError() {
    if (_error != null) {
      _error = null;
      notifyListeners();
    }
  }

  String _formatTime(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:00';
  }

  // --- Public Methods ---

  Future<void> fetchTimetable() async {
    _isLoading = true;
    _clearError();
    notifyListeners();

    try {
      final response = await _apiService.get('timetable');
      if (response is List) {
        _timetable = response.map((item) => TimetableEntry.fromJson(item)).toList();
      } else {
        throw Exception('Unexpected response format');
      }
    } catch (error) {
      _error = 'Failed to load timetable: ${error.toString()}';
      _timetable = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> bookVenue({
    required int courseId,
    required Venue venue,
    required String dayOfWeek,
    required TimeOfDay startTime,
    required TimeOfDay endTime,
    String status = 'Scheduled', required int venueId,
  }) async {
    _isLoading = true;
    _clearError();
    notifyListeners();

    try {
      final data = {
        'course_id': courseId,
        'venue_id': venue.venueId,
        'day_of_week': dayOfWeek,
        'start_time': _formatTime(startTime),
        'end_time': _formatTime(endTime),
        'status': status,
      };

      await _apiService.post('timetable', data);
      await fetchTimetable();
      return true;
    } catch (error) {
      _error = 'Booking failed: ${error.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> checkVenueAvailability({
    required int venueId,
    required String dayOfWeek,
    required TimeOfDay startTime,
    required TimeOfDay endTime,
  }) async {
    try {
      final start = _formatTime(startTime);
      final end = _formatTime(endTime);
      final response = await _apiService.get(
        'venues/availability?venue_id=$venueId&day=$dayOfWeek&start_time=$start&end_time=$end',
      );

      if (response is List && response.isNotEmpty) {
        final venue = response.firstWhere(
          (v) => v['venue_id'] == venueId,
          orElse: () => null,
        );
        return venue != null && venue['status'] == 'Available';
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  // Implementation of getAvailableCourses method
  Future<void> getAvailableCourses({
    required int venueId,
    required String dayOfWeek,
    required String startTime,
    required String endTime,
  }) async {
    _isLoading = true;
    _clearError();
    notifyListeners();

    try {
      final response = await _apiService.get(
        'courses/availability?venue_id=$venueId&day=$dayOfWeek&start_time=$startTime&end_time=$endTime',
      );

      if (response is List && response.isNotEmpty) {
        _courses = List<Map<String, dynamic>>.from(response);
      } else {
        _courses = [];
        ScaffoldMessenger.of(context!).showSnackBar(
          const SnackBar(
            content: Text('No courses available for this time slot.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      _courses = [];
      _error = 'Failed to fetch courses: ${e.toString()}';
      ScaffoldMessenger.of(context!).showSnackBar(
        SnackBar(
          content: Text('Error loading courses: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchVenues() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _apiService.get('venues');
      if (response is List) {
        _venues = List<Map<String, dynamic>>.from(response);
      }
    } catch (e) {
      _error = 'Failed to fetch venues: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> cancelBooking(int timetableId) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _apiService.delete('timetable/$timetableId');
      await fetchTimetable();
      return true;
    } catch (e) {
      _error = 'Failed to cancel booking: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<TimetableEntry> getVenueSchedule(int venueId) {
    return _timetable.where((entry) => entry.venueId == venueId).toList();
  }

  List<TimetableEntry> getDaySchedule(String dayOfWeek) {
    return _timetable.where((entry) => entry.dayOfWeek == dayOfWeek).toList();
  }

  @override
  String toString() {
    return 'TimetableProvider(isLoading: $_isLoading, entries: ${_timetable.length}, error: $_error)';
  }

  void addSchedule(Map<String, Object?> map) {}
}
