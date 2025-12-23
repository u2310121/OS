import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/socket_client.dart';
import '../Socket_service/auth_provider.dart';
import '../models/message_types.dart';

class StudentHome extends StatefulWidget {
  const StudentHome({super.key});

  @override
  State<StudentHome> createState() => _StudentHomeState();
}

class _StudentHomeState extends State<StudentHome>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoadingCourses = true;
  bool _isLoadingEnrollments = true;
  List<Map<String, dynamic>> _courses = [];
  List<Map<String, dynamic>> _enrollments = [];

  final Color primaryColor = const Color(0xFF1E2C5B);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchCourses();
    _fetchEnrollments();
  }

  Future<void> _fetchCourses() async {
    setState(() => _isLoadingCourses = true);
    final socket = context.read<SocketClient>();
    final token = context.read<AuthProvider>().token;

    try {
      final response = await socket.send(MessageTypes.courseListRequest, {
        'action': 'get_courses',
        'token': token,
      });

      if (response['success'] == true) {
        setState(() {
          _courses = List<Map<String, dynamic>>.from(response['courses']);
        });
      } else {
        _showSnack(response['message'] ?? 'Failed to fetch courses');
      }
    } catch (e) {
      _showSnack('Server connection error');
    }

    setState(() => _isLoadingCourses = false);
  }

  Future<void> _fetchEnrollments() async {
    setState(() => _isLoadingEnrollments = true);
    final socket = context.read<SocketClient>();
    final token = context.read<AuthProvider>().token;

    try {
      final response = await socket.send(MessageTypes.enrollRequest, {
        'action': 'get_enrollments',
        'token': token,
      });

      if (response['success'] == true) {
        setState(() {
          _enrollments = List<Map<String, dynamic>>.from(
            response['enrollments'],
          );
        });
      } else {
        _showSnack(response['message'] ?? 'Failed to fetch enrollments');
      }
    } catch (e) {
      _showSnack('Server connection error');
    }

    setState(() => _isLoadingEnrollments = false);
  }

  Future<void> _enrollCourse(int courseId, String courseName) async {
    final socket = context.read<SocketClient>();
    final token = context.read<AuthProvider>().token;

    try {
      final response = await socket.send(MessageTypes.enrollRequest, {
        'action': 'enroll_course',
        'token': token,
        'course_id': courseId,
      });

      _showSnack(
        response['success'] == true
            ? 'Enrolled in $courseName'
            : response['message'] ?? 'Enrollment failed',
      );

      if (response['success'] == true) {
        _fetchCourses();
        _fetchEnrollments();
      }
    } catch (e) {
      _showSnack('Server connection error');
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Dashboard'),
        backgroundColor: primaryColor,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Available Courses'),
            Tab(text: 'My Enrollments'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthProvider>().logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _isLoadingCourses
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _fetchCourses,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: _courses.length,
                    itemBuilder: (context, index) {
                      final c = _courses[index];
                      final isFull = c['enrolled'] >= c['capacity'];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          title: Text(c['courseName']),
                          subtitle: Text(
                            'Instructor: ${c['instructorName']}\nSchedule: ${c['schedule']}\nCredits: ${c['credits']}',
                          ),
                          trailing: ElevatedButton(
                            onPressed: isFull
                                ? null
                                : () => _enrollCourse(c['id'], c['courseName']),
                            child: Text(isFull ? 'Full' : 'Enroll'),
                          ),
                        ),
                      );
                    },
                  ),
                ),
          _isLoadingEnrollments
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _fetchEnrollments,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: _enrollments.length,
                    itemBuilder: (context, index) {
                      final e = _enrollments[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          title: Text(e['courseName']),
                          subtitle: Text(
                            'Status: ${e['status']}'
                            '${e['grade'] != null ? ' | Grade: ${e['grade']}' : ''}',
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ],
      ),
    );
  }
}
