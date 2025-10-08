import 'package:campus_timetable_app/screens/venues/venue_detail.dart';
import 'package:flutter/material.dart';
import 'package:campus_timetable_app/models/venue.dart';


class VenueCard extends StatelessWidget {
  final Venue venue;

  const VenueCard({super.key, required this.venue, required scheduleToday, required Null Function() onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        title: Text(venue.venueName),
        subtitle: Text('Capacity: ${venue.capacity ?? "N/A"}'),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () => _handleTap(context),
      ),
    );
  }

  void _handleTap(BuildContext context) async {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VenueDetailScreen(
            venue: venue,
          ),
        ),
      );
    }
  }

  
    
