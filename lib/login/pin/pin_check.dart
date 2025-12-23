import 'package:flutter/material.dart';
import 'pin_dots.dart';
import 'pin_service.dart';
import 'pin_keyboard.dart';

class PinCheckPage extends StatefulWidget {
  const PinCheckPage({super.key});

  @override
  State<PinCheckPage> createState() => _PinCheckPageState();
}

class _PinCheckPageState extends State<PinCheckPage> {
  String enteredPin = '';
  String? storedPin;
  bool biometricEnabled = false;
  bool isLoading = true;

  final Color primaryColor = const Color(0xFF1E2C5B);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final pin = await PinService.getPin();
    final bioEnabled = await PinService.isFingerprintEnabled();

    if (!mounted) return;

    setState(() {
      storedPin = pin;
      biometricEnabled = bioEnabled;
      isLoading = false;
    });

    // Auto-authenticate if fingerprint is enabled
    if (bioEnabled) {
      final success = await PinService.authenticateWithFingerprint();
      if (success && mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          'homepage',
          (route) => false,
        );
      }
    }
  }

  void handleKey(String val) {
    if (val == 'del') {
      if (enteredPin.isNotEmpty) {
        setState(() {
          enteredPin = enteredPin.substring(0, enteredPin.length - 1);
        });
      }
    } else if (enteredPin.length < 4) {
      setState(() {
        enteredPin += val;
      });

      if (enteredPin.length == 4) {
        Future.delayed(const Duration(milliseconds: 300), () {
          if (enteredPin == storedPin) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              'homepage',
              (route) => false,
            );
          } else {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('Noto‘g‘ri PIN!')));
            setState(() {
              enteredPin = '';
            });
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFF),
      body: SafeArea(
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/images/OXU_logo.png', height: 250),
                  const SizedBox(height: 30),
                  Icon(Icons.lock, size: 48, color: primaryColor),
                  const SizedBox(height: 20),
                  PinDotIndicator(
                    currentLength: enteredPin.length,
                    color: primaryColor,
                  ),
                  const SizedBox(height: 30),
                  PinKeyboard(
                    onPressed: handleKey,
                    color: primaryColor,
                    showFingerprint: biometricEnabled, // ✅ only one condition
                    onFingerprint: () async {
                      final success =
                          await PinService.authenticateWithFingerprint();
                      if (success) {
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          'homepage',
                          (route) => false,
                        );
                      }
                    },
                  ),
                ],
              ),
      ),
    );
  }
}
