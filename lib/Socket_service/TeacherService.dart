import 'package:term_project/config/socket_client.dart';
import 'package:term_project/models/message_types.dart';

class TeacherService {
  final SocketClient _socket;

  TeacherService(this._socket);

  /// Get all courses and optionally filter by teacherId
  Future<List<Map<String, dynamic>>> getCourses(
    String token,
    int teacherId,
  ) async {
    final response = await _socket.send(MessageTypes.courseListRequest, {
      'action': 'get_courses',
      'token': token,
    });

    if (response['success'] == true) {
      final courses = List<Map<String, dynamic>>.from(response['courses']);
      // Filter only teacher's courses
      return courses.where((c) => c['instructorId'] == teacherId).toList();
    }
    return [];
  }

  /// Get all enrollments and filter by teacher's courses
  Future<List<Map<String, dynamic>>> getEnrollments(
    String token,
    List<int> courseIds,
  ) async {
    final response = await _socket.send(MessageTypes.enrollRequest, {
      'action': 'get_enrollments',
      'token': token,
    });

    if (response['success'] == true) {
      final enrollments = List<Map<String, dynamic>>.from(
        response['enrollments'],
      );
      return enrollments
          .where((e) => courseIds.contains(e['courseId']))
          .toList();
    }
    return [];
  }

  /// Optional: update student grade (future feature)
  Future<Map<String, dynamic>> updateGrade(
    String token,
    int enrollmentId,
    String grade,
  ) {
    return _socket.send(MessageTypes.enrollRequest, {
      'action': 'update_grade',
      'token': token,
      'enrollment_id': enrollmentId,
      'grade': grade,
    });
  }
}
