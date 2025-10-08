import 'package:flutter/material.dart';
import 'package:campus_timetable_app/models/venue.dart';

class VenueDetailScreen extends StatefulWidget {
  final Venue venue;

  const VenueDetailScreen({
    super.key,
    required this.venue,
  });

  @override
  // ignore: library_private_types_in_public_api
  _VenueDetailScreenState createState() => _VenueDetailScreenState();
}

class _VenueDetailScreenState extends State<VenueDetailScreen> {
  
  bool isBooking = false;
  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: Text(widget.venue.venueName)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            if (widget.venue.location != null)
              _infoTile('Location', widget.venue.location!),
            if (widget.venue.capacity != null)
              _infoTile('Capacity', '${widget.venue.capacity} people'),
            if (widget.venue.facilities != null)
              _infoTile('Facilities', widget.venue.facilities!),
            const Divider(),
            if (isBooking)
              const Padding(
                padding: EdgeInsets.only(top: 16.0),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }

  Widget _infoTile(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
 
  }
