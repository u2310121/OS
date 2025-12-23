class Course {
  final int id;
  final String courseCode;
  final String courseName;
  final String instructorName;
  final int credits;
  final int capacity;
  final int enrolled;

  Course({
    required this.id,
    required this.courseCode,
    required this.courseName,
    required this.instructorName,
    required this.credits,
    required this.capacity,
    required this.enrolled,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'],
      courseCode: json['courseCode'],
      courseName: json['courseName'],
      instructorName: json['instructorName'],
      credits: json['credits'],
      capacity: json['capacity'],
      enrolled: json['enrolled'],
    );
  }
}
