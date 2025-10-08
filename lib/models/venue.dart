class Venue {
  final int venueId;
  final String venueName;
  final int? capacity;
  final String? location;
  final String? facilities;
  String? _currentStatus; // Computed based on timetable

  Venue({
    required this.venueId,
    required this.venueName,
    this.capacity,
    this.location,
    this.facilities,
  });

  factory Venue.fromJson(Map<String, dynamic> json) {
    return Venue(
      venueId: json['venue_id'],
      venueName: json['venue_name'],
      capacity: json['capacity'],
      location: json['location'],
      facilities: json['facilities'],
    );
  }

  // Getter for status that can be set based on timetable
  String get status => _currentStatus ?? 'Unknown';
  set status(String value) => _currentStatus = value;
}