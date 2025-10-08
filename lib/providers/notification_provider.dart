import 'package:campus_timetable_app/models/notification.dart';
import 'package:flutter/material.dart';
import 'package:campus_timetable_app/services/api_service.dart';

class NotificationProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<VenueNotification> _notifications = [];
  bool _isLoading = false;

  List<VenueNotification> get notifications => _notifications;
  bool get isLoading => _isLoading;

  Future<void> fetchNotifications() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final response = await _apiService.get('notifications');
      _notifications = (response as List)
          .map((item) => VenueNotification.fromJson(item))
          .toList();
    } catch (error) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(int notificationId) async {
    try {
      await _apiService.post('notifications/$notificationId/mark-read', {});
      await fetchNotifications();
    } catch (error) {
      throw('Error marking notification as read: $error');
    }
  }
}