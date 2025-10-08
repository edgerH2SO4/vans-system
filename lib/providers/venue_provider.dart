import 'package:campus_timetable_app/models/venue.dart';
import 'package:campus_timetable_app/providers/timetable_provider.dart';
import 'package:campus_timetable_app/services/api_service.dart';
import 'package:flutter/material.dart';

class VenueProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final TimetableProvider _timetableProvider;

  List<Venue> _venues = [];
  bool _isLoading = false;

  VenueProvider(this._timetableProvider);

  List<Venue> get venues => _venues;
  bool get isLoading => _isLoading;

  Future<void> fetchVenues() async {
    _setLoading(true);

    try {
      final response = await _apiService.get('venues');
      _venues = (response is List)
          ? response.map((json) => Venue.fromJson(json)).toList()
          : [];
      
      // Update venue statuses based on timetable
      _updateVenueStatuses();
    } catch (error) {
      _venues = [];
    } finally {
      _setLoading(false);
    }
  }

  void _updateVenueStatuses() {
    final now = DateTime.now();
    final currentDay = _getDayOfWeek(now.weekday);
    final currentTime = '${now.hour}:${now.minute}:00';

    for (final venue in _venues) {
      final schedules = _timetableProvider.getVenueSchedule(venue.venueId)
          .where((entry) => entry.dayOfWeek == currentDay)
          .where((entry) => _isTimeBetween(currentTime, entry.startTime, entry.endTime))
          .toList();

      if (schedules.isNotEmpty) {
        venue.status = schedules.first.status == 'Scheduled' ? 'In Use' : 'Free';
      } else {
        venue.status = 'Free';
      }
    }
    notifyListeners();
  }

  String _getDayOfWeek(int weekday) {
    switch (weekday) {
      case 1: return 'Monday';
      case 2: return 'Tuesday';
      case 3: return 'Wednesday';
      case 4: return 'Thursday';
      case 5: return 'Friday';
      case 6: return 'Saturday';
      case 7: return 'Sunday';
      default: return 'Monday';
    }
  }

  bool _isTimeBetween(String current, String start, String end) {
    // Simple time comparison (you might want a more robust implementation)
    return current.compareTo(start) >= 0 && current.compareTo(end) <= 0;
  }

  List<Venue> getFreeVenues() {
    return _venues.where((venue) => venue.status == 'Free').toList();
  }

  List<Venue> getInUseVenues() {
    return _venues.where((venue) => venue.status == 'In Use').toList();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
    Future<void> addVenue(Map<String, dynamic> data) async {
    try {
      await _apiService.post('venues', data);
      await fetchVenues();
    } catch (error) {
      debugPrint('Error adding venue: $error');
      rethrow;
    }
  }

}