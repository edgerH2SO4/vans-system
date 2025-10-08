import 'package:flutter/material.dart';
import 'package:campus_timetable_app/models/timetable.dart';

class ScheduleCard extends StatelessWidget {
  final TimetableEntry schedule;
  final VoidCallback onTap;

  const ScheduleCard({
    super.key,
    required this.schedule,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                schedule.courseName ?? 'Unknown Course',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Venue: ${schedule.venueName ?? 'Unknown'}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 4),
              Text(
                '${schedule.dayOfWeek}, ${_formatTime(schedule.startTime, context)} - ${_formatTime(schedule.endTime, context)}', // Pass context to _formatTime
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 4),
              Chip(
                label: Text(
                  schedule.status,
                  style: const TextStyle(color: Colors.white),
                ),
                backgroundColor: _getStatusColor(schedule.status),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // The method now correctly accepts a BuildContext to format time
  String _formatTime(String time, BuildContext context) {
    try {
      final timeParts = time.split(':');
      final hour = int.parse(timeParts[0]);
      final minute = int.parse(timeParts[1]);
      final timeOfDay = TimeOfDay(hour: hour, minute: minute);
      return timeOfDay.format(context); // This now works correctly
    } catch (e) {
      return time; // In case of format error, return original time
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'scheduled':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      case 'completed':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}