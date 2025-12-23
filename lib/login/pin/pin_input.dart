import 'package:flutter/material.dart';

import 'pin_dots.dart';
import 'pin_keyboard.dart';
import 'pin_reinput.dart';

class PinInputPage extends StatefulWidget {
  const PinInputPage({super.key});

  @override
  State<PinInputPage> createState() => _PinInputPageState();
}

class _PinInputPageState extends State<PinInputPage> {
  String pin = '';
  final Color primaryColor = const Color(0xFF1E2C5B);

  void handleKey(String val) {
    if (val == 'del') {
      setState(() {
        pin = pin.substring(0, pin.length - 1);
      });
    } else if (pin.length < 4) {
      setState(() {
        pin += val;
      });
      if (pin.length == 4) {
        Future.delayed(const Duration(milliseconds: 300), () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => PinReInputPage(initialPin: pin),
            ),
          );
        });
      }
    }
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
            Icon(Icons.lock, size: 48, color: primaryColor),
            const SizedBox(height: 20),
            PinDotIndicator(currentLength: pin.length, color: primaryColor),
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