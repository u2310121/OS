import 'package:term_project/config/socket_client.dart';
import 'package:term_project/models/message_types.dart';

class AuthService {
  final SocketClient _socket;

  AuthService(this._socket);

  Future<Map<String, dynamic>> login(
    String username,
    String password,
    String role,
  ) {
    return _socket.send(MessageTypes.authRequest, {
      'action': 'authenticate',
      'username': username,
      'password': password,
      'role': role,
    });
  }

  Future<void> logout(String token) {
    return _socket.send(MessageTypes.logout, {
      'action': 'logout',
      'token': token,
    });
  }
}
