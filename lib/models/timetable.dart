class TimetableEntry {
  final int timetableId;
  final int courseId;
  final int venueId;
  final String dayOfWeek;
  final String startTime;
  final String endTime;
  final String status;
  final String? courseName;
  final String? venueName;

  TimetableEntry({
    required this.timetableId,
    required this.courseId,
    required this.venueId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.status,
    this.courseName,
    this.venueName,
  });

  factory TimetableEntry.fromJson(Map<String, dynamic> json) {
    return TimetableEntry(
      timetableId: json['timetable_id'] ?? 0,  
      courseId: json['course_id'] ?? 0,        
      venueId: json['venue_id'] ?? 0,        
      dayOfWeek: json['day_of_week'] ?? '',   
      startTime: json['start_time'] ?? '',     
      endTime: json['end_time'] ?? '',         
      status: json['status'] ?? '',            
      courseName: json['course_name'],         
      venueName: json['venue_name'],           
    );
  }

  static TimetableEntry empty() {
  return TimetableEntry(
    timetableId: -1,
    courseId: -1,
    venueId: -1,
    dayOfWeek: '',
    startTime: '',
    endTime: '',
    status: '',
    courseName: null,
    venueName: null,
  );
}

}
