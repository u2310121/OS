import 'package:animated_splash_screen/animated_splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:lottie/lottie.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:term_project/login/login_page.dart';
import 'package:term_project/login/pin/pin_check.dart';
import 'package:term_project/login/pin/pin_input.dart';

class Splashscreen extends StatefulWidget {
  const Splashscreen({super.key});

  @override
  State<Splashscreen> createState() => _SplashscreenState();
}

class _SplashscreenState extends State<Splashscreen> {
  final secureStorage = FlutterSecureStorage();
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: decideNextScreen(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Center(child: CircularProgressIndicator());
        }

        Widget next;

        switch (snapshot.data) {
          case 'login':
            next = LoginPage();
            break;
          case 'setpin':
            next = PinInputPage(); // show PIN creation screen
            break;
          case 'pincheck':
          default:
            next = PinCheckPage(); // validate PIN screen
            break;
        }

        return AnimatedSplashScreen(
          splash: Center(child: Lottie.asset('assets/animation/logo.json')),
          nextScreen: next,
          duration: 2600,
          splashIconSize: 350,
        );
      },
    );
  }

  Future<String> decideNextScreen() async {
    final prefs = await SharedPreferences.getInstance();

    final signed = prefs.getBool('signed') ?? false;
    final hasPin = prefs.getBool('hasPin') ?? false;
    final biometricEnabled = prefs.getBool('isbiometricenabled') ?? false;
    print("signed:$signed");
    print("haspin:$hasPin");
    print("biometricEnabled:$biometricEnabled");
    if (!signed) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear(); // removes all keys
      await secureStorage.deleteAll();

      return 'login';
    }

    if (!hasPin) {
      return 'setpin';
    }

    return 'pincheck';
  }
}
