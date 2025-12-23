import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/socket_client.dart';
import '../Socket_service/auth_provider.dart';
import '../models/message_types.dart';

class TeacherHome extends StatefulWidget {
  const TeacherHome({super.key});

  @override
  State<TeacherHome> createState() => _TeacherHomeState();
}

class _TeacherHomeState extends State<TeacherHome>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoadingCourses = true;
  bool _isLoadingEnrollments = true;

  List<Map<String, dynamic>> _myCourses = [];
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
        // Filter only teacher's courses
        setState(() {
          _myCourses = List<Map<String, dynamic>>.from(
            response['courses'],
          ).where((c) => c['instructorId'] == response['userId']).toList();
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
          // Filter enrollments for teacher's courses
          _enrollments =
              List<Map<String, dynamic>>.from(response['enrollments'])
                  .where((e) => _myCourses.any((c) => c['id'] == e['courseId']))
                  .toList();
        });
      } else {
        _showSnack(response['message'] ?? 'Failed to fetch enrollments');
      }
    } catch (e) {
      _showSnack('Server connection error');
    }

    setState(() => _isLoadingEnrollments = false);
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
        title: const Text('Teacher Dashboard'),
        backgroundColor: primaryColor,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'My Courses'),
            Tab(text: 'Enrollments'),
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
                    itemCount: _myCourses.length,
                    itemBuilder: (context, index) {
                      final c = _myCourses[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          title: Text(c['courseName']),
                          subtitle: Text(
                            'Schedule: ${c['schedule']}\nCredits: ${c['credits']}\nEnrolled: ${c['enrolled']}/${c['capacity']}',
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
                          title: Text(e['studentName']),
                          subtitle: Text(
                            'Course: ${e['courseName']}\nStatus: ${e['status']}'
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
