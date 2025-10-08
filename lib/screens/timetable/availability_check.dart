
import 'package:campus_timetable_app/widgets/venue_booking_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:campus_timetable_app/models/venue.dart';

import 'package:campus_timetable_app/services/api_service.dart';

class AvailabilityCheckScreen extends StatefulWidget {
  final DateTime selectedDate;

  const AvailabilityCheckScreen({super.key, required this.selectedDate});

  @override
  // ignore: library_private_types_in_public_api
  _AvailabilityCheckScreenState createState() => _AvailabilityCheckScreenState();
}

class _AvailabilityCheckScreenState extends State<AvailabilityCheckScreen> {
  TimeOfDay _startTime = TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = TimeOfDay(hour: 10, minute: 0);
  List<dynamic> _availableVenues = [];
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    final dayName = DateFormat('EEEE').format(widget.selectedDate);

    return Scaffold(
      appBar: AppBar(title: const Text('Check Availability')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              'Selected Date: ${DateFormat('MMM d, y').format(widget.selectedDate)} ($dayName)',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),

            // Time pickers
            Row(
              children: [
                Expanded(
                  child: ListTile(
                    title: const Text('Start Time'),
                    subtitle: Text(_startTime.format(context)),
                    trailing: const Icon(Icons.access_time),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: _startTime,
                      );
                      if (picked != null) {
                        setState(() => _startTime = picked);
                      }
                    },
                  ),
                ),
                Expanded(
                  child: ListTile(
                    title: const Text('End Time'),
                    subtitle: Text(_endTime.format(context)),
                    trailing: const Icon(Icons.access_time),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: _endTime,
                      );
                      if (picked != null) {
                        setState(() => _endTime = picked);
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            ElevatedButton.icon(
              icon: const Icon(Icons.search),
              label: const Text('Check Availability'),
              onPressed: _checkAvailability,
            ),
            const SizedBox(height: 20),

            _loading
                ? const Center(child: CircularProgressIndicator())
                : _availableVenues.isEmpty
                    ? const Text('No venues available. Try a different time.')
                    : Expanded(
                        child: ListView.builder(
                          itemCount: _availableVenues.length,
                          itemBuilder: (context, index) {
                            final venueJson = _availableVenues[index];
                            final venue = Venue.fromJson(venueJson);

                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      venue.venueName,
                                      style: Theme.of(context).textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 8),
                                    if (venue.location != null)
                                      Text('Location: ${venue.location}'),
                                    if (venue.capacity != null)
                                      Text('Capacity: ${venue.capacity}'),
                                    if (venue.facilities != null)
                                      Text('Facilities: ${venue.facilities}'),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Status: ${venueJson['status'] ?? 'Unknown'}',
                                      style: TextStyle(
                                        color: (venueJson['status'] == 'Available')
                                            ? Colors.green
                                            : Colors.red,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    if (venueJson['status'] == 'Available')
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: ElevatedButton(
                                          onPressed: () => _bookVenue(venue),
                                          child: const Text('Book Now'),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ],
        ),
      ),
    );
  }

  Future<void> _bookVenue(Venue venue) async {
    final day = DateFormat('EEEE').format(widget.selectedDate);
    final startStr = _formatTime(_startTime);
    final endStr = _formatTime(_endTime);

    final booked = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => VenueBookingScreen(
          venueId: venue.venueId,
          day: day,
          startTime: startStr,
          endTime: endStr,
          venue: venue,
        ),
      ),
    );

    if (booked == true) {
      
      _checkAvailability();
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Venue booked successfully!')),
      );
    }
  }

  void _checkAvailability() async {
    final day = DateFormat('EEEE').format(widget.selectedDate);
    final startStr = _formatTime(_startTime);
    final endStr = _formatTime(_endTime);

    setState(() {
      _loading = true;
      _availableVenues.clear();
    });

    final apiService = ApiService();

    try {
      final response = await apiService.get(
        'venues/availability?day=$day&start_time=$startStr&end_time=$endStr',
      );

      setState(() {
        _availableVenues = response;
      });
    } catch (e) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  String _formatTime(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:00';
  }
}