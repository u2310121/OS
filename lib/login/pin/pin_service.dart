import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class PinService {
  static const _storage = FlutterSecureStorage();
  static const _pinKey = 'user_app_pin';
  static const _biometricKey = 'fingerprint_enabled';

  static Future<void> savePin(String pin) async {
    await _storage.write(key: _pinKey, value: pin);
  }

  static Future<String?> getPin() async {
    return await _storage.read(key: _pinKey);
  }

  static Future<void> setFingerprintEnabled(bool enabled) async {
    await _storage.write(key: _biometricKey, value: enabled.toString());
  }

  static Future<bool> isFingerprintEnabled() async {
    final val = await _storage.read(key: _biometricKey);
    return val?.toLowerCase() == 'true';
  }

  static Future<bool> authenticateWithFingerprint() async {
    final auth = LocalAuthentication();

    try {
      return await auth.authenticate(
        localizedReason: 'Verify your identity',
        biometricOnly: true,
      );
    } catch (e) {
      print("Biometric error: $e");
      return false;
    }
  }
}
