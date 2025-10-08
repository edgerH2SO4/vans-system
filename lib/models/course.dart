class Course {
  final int courseId;
  final String courseCode;
  final String courseName;
  final String? department;
  final String? level;

  Course({
    required this.courseId,
    required this.courseCode,
    required this.courseName,
    this.department,
    this.level,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      courseId: json['course_id'],
      courseCode: json['course_code'],
      courseName: json['course_name'],
      department: json['department'],
      level: json['level'],
    );
  }

  get id => null;

  get code => null;

  get name => null;

  Map<String, dynamic> toJson() {
    return {
      'course_id': courseId,
      'course_code': courseCode,
      'course_name': courseName,
      'department': department,
      'level': level,
    };
  }
}