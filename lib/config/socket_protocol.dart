import 'dart:typed_data';

class SocketProtocol {
  static Uint8List buildHeader(
    int messageType,
    int payloadLength, {
    int sessionId = 0,
    int sequence = 0,
  }) {
    final header = ByteData(16);
    header.setUint32(0, messageType, Endian.big);
    header.setUint32(4, payloadLength, Endian.big);
    header.setUint32(8, sessionId, Endian.big);
    header.setUint32(12, sequence, Endian.big);
    return header.buffer.asUint8List();
  }
}
