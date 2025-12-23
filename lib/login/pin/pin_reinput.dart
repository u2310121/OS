import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'pin_dots.dart';
import 'pin_keyboard.dart';
import 'pin_service.dart';

class PinReInputPage extends StatefulWidget {
  final String initialPin;

  const PinReInputPage({super.key, required this.initialPin});

  @override
  State<PinReInputPage> createState() => _PinReInputPageState();
}

class _PinReInputPageState extends State<PinReInputPage> {
  String rePin = '';
  final Color primaryColor = const Color(0xFF1E2C5B);

  void handleKey(String val) {
    if (val == 'del') {
      setState(() {
        rePin = rePin.isNotEmpty ? rePin.substring(0, rePin.length - 1) : '';
      });
    } else if (rePin.length < 4) {
      setState(() {
        rePin += val;
      });

      if (rePin.length == 4) {
        Future.delayed(const Duration(milliseconds: 300), () async {
          if (rePin == widget.initialPin) {
            await PinService.savePin(rePin);
            await _askFingerprint();
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('PIN mos emas!')),
            );
            setState(() => rePin = '');
          }
        });
      }
    }
  }

  /// Ask user if they want to enable biometric authentication
  Future<void> _askFingerprint() async {
    // ✅ Still keep this for onboarding check if needed
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasPin', true);

    final enable = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Barmoq izi'),
        content: const Text('Barmoq izi bilan kirishni yoqmoqchimisiz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Yo‘q'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ha'),
          ),
        ],
      ),
    );

    // ✅ Set biometric flag in secure storage
    await PinService.setFingerprintEnabled(enable ?? false);

    if (!mounted) return;
    Navigator.pushReplacementNamed(context, 'homepage');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFF),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/images/OXU_logo.png', height: 250),
            const SizedBox(height: 30),
            Icon(Icons.lock_outline, size: 48, color: primaryColor),
            const SizedBox(height: 20),
            PinDotIndicator(currentLength: rePin.length, color: primaryColor),
            const SizedBox(height: 30),
            PinKeyboard(
              onPressed: handleKey,
              color: primaryColor,
              showFingerprint: false,
            ),
          ],
        ),
      ),
    );
  }
}
