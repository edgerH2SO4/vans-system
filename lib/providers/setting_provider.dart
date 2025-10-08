
import 'package:flutter/material.dart';

class SettingsProvider with ChangeNotifier {
  bool _isDarkMode = false;
  bool _autoRefresh = true;
  String _timeFormat = '24h';
  String _defaultView = 'Week';
  bool _venueAlerts = true;
  bool _bookingAlerts = true;

  bool get isDarkMode => _isDarkMode;
  bool get autoRefresh => _autoRefresh;
  String get timeFormat => _timeFormat;
  String get defaultView => _defaultView;
  bool get venueAlerts => _venueAlerts;
  bool get bookingAlerts => _bookingAlerts;

  void toggleDarkMode(bool value) {
    _isDarkMode = value;
    notifyListeners();
  }

  void toggleAutoRefresh(bool value) {
    _autoRefresh = value;
    notifyListeners();
  }

  void setTimeFormat(String value) {
    _timeFormat = value;
    notifyListeners();
  }

  void setDefaultView(String value) {
    _defaultView = value;
    notifyListeners();
  }

  void toggleVenueAlerts(bool value) {
    _venueAlerts = value;
    notifyListeners();
  }

  void toggleBookingAlerts(bool value) {
    _bookingAlerts = value;
    notifyListeners();
  }
}

