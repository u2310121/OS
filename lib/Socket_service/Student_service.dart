import 'package:term_project/config/socket_client.dart';
import 'package:term_project/models/message_types.dart';

class StudentService {
  final SocketClient _socket;

  StudentService(this._socket);

  Future<List<Map<String, dynamic>>> getCourses(String token) async {
    final response = await _socket.send(MessageTypes.courseListRequest, {
      'action': 'get_courses',
      'token': token,
    });
    if (response['success'] == true) {
      return List<Map<String, dynamic>>.from(response['courses']);
    }
    return [];
  }

  Future<Map<String, dynamic>> enrollCourse(String token, int courseId) {
    return _socket.send(MessageTypes.enrollRequest, {
      'action': 'enroll_course',
      'token': token,
      'course_id': courseId,
    });
  }
}
