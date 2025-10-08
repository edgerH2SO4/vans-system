import 'package:intl/intl.dart';

class VenueNotification {
  final int? notificationId;
  final int? venueId;
  final DateTime? startTime;
  final DateTime? endTime;
  final String status;
  final DateTime? createdAt;
  final String? venueName;

  VenueNotification({
    this.notificationId,
    this.venueId,
    this.startTime,
    this.endTime,
    required this.status,
    this.createdAt,
    this.venueName,
  });

  /// Smart date parser: tries multiple formats.
  static DateTime? _parseDate(String? dateStr) {
    if (dateStr == null) return null;

    try {
      // First attempt ISO8601 (e.g. 2025-04-23T10:30:00Z)
      return DateTime.parse(dateStr);
    } catch (_) {
      try {
        // Fallback: MySQL style e.g. '2025-04-23 10:30:00'
        return DateFormat('yyyy-MM-dd HH:mm:ss').parse(dateStr, true).toLocal();
      } catch (_) {
        // If all fails: return null.
        return null;
      }
    }
  }

  factory VenueNotification.fromJson(Map<String, dynamic> json) {
    return VenueNotification(
      notificationId: json['notification_id'],
      venueId: json['venue_id'],
      startTime: _parseDate(json['start_time']),
      endTime: _parseDate(json['end_time']),
      status: json['status'] ?? 'unknown',
      createdAt: _parseDate(json['created_at']),
      venueName: json['venue_name'],
    );
  }
}
