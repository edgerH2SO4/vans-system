import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';
import 'package:campus_timetable_app/providers/timetable_provider.dart';
import 'package:campus_timetable_app/screens/timetable/add_schedule.dart';
import 'package:campus_timetable_app/screens/timetable/availability_check.dart';
import 'package:campus_timetable_app/models/timetable.dart';
import 'package:campus_timetable_app/providers/auth_provider.dart';


class TimetableView extends StatefulWidget {
  const TimetableView({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _TimetableViewState createState() => _TimetableViewState();
}

class _TimetableViewState extends State<TimetableView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TimetableProvider>(context, listen: false).fetchTimetable();
    });
  }

 @override
Widget build(BuildContext context) {
  final timetableProvider = Provider.of<TimetableProvider>(context);
  final authProvider = Provider.of<AuthProvider>(context);
  final isAdmin = authProvider.role == 'admin';

  return Scaffold(
    appBar: AppBar(title: const Text('Timetable')),
    body: timetableProvider.isLoading
        ? const Center(child: CircularProgressIndicator())
        : SfCalendar(
            view: CalendarView.week,
            dataSource: _getCalendarDataSource(timetableProvider.timetable),
            onTap: (CalendarTapDetails details) {
              if (details.targetElement == CalendarElement.calendarCell && details.date != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AvailabilityCheckScreen(
                      selectedDate: details.date!,
                    ),
                  ),
                );
              }
            },
          ),
    floatingActionButton: isAdmin
        ? FloatingActionButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddScheduleScreen()),
              );
            },
            child: const Icon(Icons.add),
          )
        : null,
  );
}

  _AppointmentDataSource _getCalendarDataSource(List<TimetableEntry> timetable) {
    List<Appointment> appointments = [];
    DateTime now = DateTime.now();

    for (var item in timetable) {
      try {
        if (item.dayOfWeek.isEmpty) {
          continue;
        }

        int targetWeekday = _dayOfWeekToInt(item.dayOfWeek);
        DateTime baseDate = now.subtract(Duration(days: now.weekday - 1)); // Move to Monday
        DateTime eventDate = baseDate.add(Duration(days: targetWeekday - 1));

        final startParts = item.startTime.split(':');
        final endParts = item.endTime.split(':');

        appointments.add(Appointment(
          startTime: DateTime(
            eventDate.year,
            eventDate.month,
            eventDate.day,
            int.parse(startParts[0]),
            int.parse(startParts[1]),
          ),
          endTime: DateTime(
            eventDate.year,
            eventDate.month,
            eventDate.day,
            int.parse(endParts[0]),
            int.parse(endParts[1]),
          ),
          subject: '${item.courseName} at ${item.venueName}',
          color: Colors.blue,
        ));
      } catch (e) {
        ("Error processing timetable item: $e");
      }
    }

    return _AppointmentDataSource(appointments);
  }

  int _dayOfWeekToInt(String day) {
    switch (day.toLowerCase()) {
      case 'monday':
        return DateTime.monday;
      case 'tuesday':
        return DateTime.tuesday;
      case 'wednesday':
        return DateTime.wednesday;
      case 'thursday':
        return DateTime.thursday;
      case 'friday':
        return DateTime.friday;
      case 'saturday':
        return DateTime.saturday;
      case 'sunday':
        return DateTime.sunday;
      default:
        return DateTime.monday; // fallback
    }
  }
}

class _AppointmentDataSource extends CalendarDataSource {
  _AppointmentDataSource(List<Appointment> source) {
    appointments = source;
  }
}
