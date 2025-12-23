import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:term_project/Screens/Admin_Homepage.dart';
import 'package:term_project/Screens/Teacher_Homepage.dart';
import 'package:term_project/Screens/Student_Homepage.dart';
import 'package:term_project/models/user_role.dart';

class RoleRouter extends StatefulWidget {
  const RoleRouter({super.key});

  @override
  State<RoleRouter> createState() => _RoleRouterState();
}

class _RoleRouterState extends State<RoleRouter> {
  final storage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    _routeByRole();
  }

  Future<void> _routeByRole() async {
    final roleStr = await storage.read(key: 'user_role');
    final role = parseRole(roleStr ?? 'student');

    Widget target;

    switch (role) {
      case UserRole.teacher:
        target = const TeacherHome();
        break;
      case UserRole.admin:
        target = const AdminHome();
        break;
      case UserRole.student:
      default:
        target = const StudentHome();
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => target),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
