import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

class SocketClient {
  Socket? _socket;
  int _sessionId = 0;
  int _sequence = 0;

  bool get isConnected => _socket != null;

  // Connect to server
  Future<bool> connect({required String host, int port = 8080}) async {
    try {
      _socket = await Socket.connect(host, port);
      _socket!.listen(_onData, onError: _onError, onDone: _onDone);
      print('Connected to $host:$port');
      return true;
    } catch (e) {
      print('Socket connection error: $e');
      return false;
    }
  }

  // Disconnect
  Future<void> disconnect() async {
    await _socket?.close();
    _socket = null;
  }

  // Send message
  Future<Map<String, dynamic>> send(
    int messageType,
    Map<String, dynamic> payload,
  ) async {
    if (_socket == null) throw Exception('Socket not connected');

    // Convert payload to JSON
    final jsonPayload = jsonEncode(payload);
    final payloadBytes = utf8.encode(jsonPayload);

    // Build header
    final header = ByteData(16);
    header.setUint32(0, messageType, Endian.big);
    header.setUint32(4, payloadBytes.length, Endian.big);
    header.setUint32(8, _sessionId, Endian.big);
    header.setUint32(12, _sequence++, Endian.big);

    _socket!.add(header.buffer.asUint8List());
    _socket!.add(payloadBytes);

    // Wait for response
    final completer = Completer<Map<String, dynamic>>();
    _responseCompleter = completer; // store for onData
    return completer.future;
  }

  Completer<Map<String, dynamic>>? _responseCompleter;

  void _onData(Uint8List data) {
    try {
      if (_responseCompleter == null) return;

      // Skip header for now
      final jsonData = utf8.decode(data.sublist(16));
      final response = jsonDecode(jsonData) as Map<String, dynamic>;
      _responseCompleter!.complete(response);
      _responseCompleter = null;
    } catch (e) {
      _responseCompleter?.completeError('Invalid response: $e');
      _responseCompleter = null;
    }
  }

  void _onError(error) {
    print('Socket error: $error');
    _responseCompleter?.completeError(error);
  }

  void _onDone() {
    print('Socket connection closed');
    _socket = null;
  }
}
