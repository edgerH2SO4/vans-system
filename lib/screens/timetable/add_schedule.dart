
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:campus_timetable_app/providers/timetable_provider.dart';
import 'package:campus_timetable_app/providers/venue_provider.dart';
import 'package:campus_timetable_app/providers/course_provider.dart'; 
import 'package:campus_timetable_app/models/venue.dart';

class AddScheduleScreen extends StatefulWidget {
  const AddScheduleScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _AddScheduleScreenState createState() => _AddScheduleScreenState();
}

class _AddScheduleScreenState extends State<AddScheduleScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedCourse;
  String? _selectedVenue;
  String? _selectedDay = 'Monday';
  TimeOfDay _startTime = TimeOfDay.now();
  TimeOfDay _endTime = TimeOfDay.now();

  @override
  void initState() {
    super.initState();
    Provider.of<VenueProvider>(context, listen: false).fetchVenues();
    Provider.of<CourseProvider>(context, listen: false).fetchCourses(context); // Fetch courses
  }

  @override
  Widget build(BuildContext context) {
    final venueProvider = Provider.of<VenueProvider>(context);
    final courseProvider = Provider.of<CourseProvider>(context); // Access the course provider

    return Scaffold(
      appBar: AppBar(title: const Text('Add New Schedule')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                DropdownButtonFormField<String>(
                  value: _selectedCourse,
                  hint: const Text('Select Course'),
                  items: courseProvider.courses.isEmpty
                      ? [const DropdownMenuItem(value: null, child: Text('No Courses Available'))]
                      : courseProvider.courses.map((course) {
                          return DropdownMenuItem(
                            value: course.courseId.toString(),
                            child: Text(course.courseName),
                          );
                        }).toList(),
                  onChanged: (value) => setState(() => _selectedCourse = value),
                  validator: (value) => value == null ? 'Please select a course' : null,
                ),
                const SizedBox(height: 20),
                DropdownButtonFormField<String>(
                  value: _selectedVenue,
                  hint: const Text('Select Venue'),
                  items: venueProvider.venues.isEmpty
                      ? [const DropdownMenuItem(value: null, child: Text('No Venues Available'))]
                      : venueProvider.venues.map((Venue venue) {
                          return DropdownMenuItem(
                            value: venue.venueId.toString(),
                            child: Text(venue.venueName),
                          );
                        }).toList(),
                  onChanged: (value) => setState(() => _selectedVenue = value),
                  validator: (value) => value == null ? 'Please select a venue' : null,
                ),
                const SizedBox(height: 20),
                DropdownButtonFormField<String>(
                  value: _selectedDay,
                  items: ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday']
                      .map((day) => DropdownMenuItem(value: day, child: Text(day)))
                      .toList(),
                  onChanged: (value) => setState(() => _selectedDay = value),
                ),
                const SizedBox(height: 20),
                ListTile(
                  title: const Text('Start Time'),
                  subtitle: Text(_startTime.format(context)),
                  trailing: const Icon(Icons.access_time),
                  onTap: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: _startTime,
                    );
                    if (time != null) setState(() => _startTime = time);
                  },
                ),
                ListTile(
                  title: const Text('End Time'),
                  subtitle: Text(_endTime.format(context)),
                  trailing: const Icon(Icons.access_time),
                  onTap: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: _endTime,
                    );
                    if (time != null) setState(() => _endTime = time);
                  },
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: _submitForm,
                  child: const Text('Save Schedule'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final timetableProvider = Provider.of<TimetableProvider>(context, listen: false);
    timetableProvider.addSchedule(<String, Object?>{}); // Fetch schedules to ensure they are updated
  }
  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final timetableProvider = Provider.of<TimetableProvider>(context, listen: false);
      Provider.of<CourseProvider>(context, listen: false);
      Provider.of<VenueProvider>(context, listen: false);

      final courseId = _selectedCourse;
      final venueId = _selectedVenue;
      final dayOfWeek = _selectedDay;
      final startTime = '${_startTime.hour}:${_startTime.minute}';
      final endTime = '${_endTime.hour}:${_endTime.minute}';

      if (courseId != null && venueId != null && dayOfWeek != null) {
        timetableProvider.addSchedule({
          'courseId': courseId,
          'venueId': venueId,
          'dayOfWeek': dayOfWeek,
          'startTime': startTime,
          'endTime': endTime,
        });
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill in all fields')),
        );
      }
      
    }
  }
}
