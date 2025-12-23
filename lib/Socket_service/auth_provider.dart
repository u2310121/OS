import 'package:flutter/material.dart';
import 'package:term_project/Socket_service/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  String? token;

  AuthProvider(this._authService);

  bool get isLoggedIn => token != null;

  Future<bool> login(String u, String p, String r) async {
    final response = await _authService.login(u, p, r);
    token = response['token'] as String?;
    notifyListeners();
    return token != null;
  }

  void logout() {
    token = null;
    notifyListeners();
  }
}
