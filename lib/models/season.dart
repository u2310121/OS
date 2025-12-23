import 'package:flutter/material.dart';

enum Season {
  autumn,
  winter,

  // later: winter, spring, summer
}

class SeasonTheme {
  final List<Color> backgroundGradient;
  final Color userBubble;
  final Color assistantBubble;
  final Color assistantText;

  const SeasonTheme({
    required this.backgroundGradient,
    required this.userBubble,
    required this.assistantBubble,
    required this.assistantText,
  });

  /// Helper to fetch theme for each season
  static SeasonTheme getTheme(Season season) {
    switch (season) {
      case Season.autumn:
        return const SeasonTheme(
          backgroundGradient: [
            Color(0xFFB3E5FC), // light sky blue
            Color(0xFFFFF8E1), // warm cream
          ],
          userBubble: Color(0xFF0288D1), // vivid blue
          assistantBubble: Colors.white, // pale amber
          assistantText: Color(0xFF4E342E), // dark brown text
        );
      case Season.winter:
        return const SeasonTheme(
          backgroundGradient: [
            Color.fromARGB(255, 196, 234, 247), // icy blue
            Color.fromARGB(255, 249, 252, 245), // soft frost / off-white
          ],
          userBubble: Color(0xFF0288D1), // deep winter blue
          assistantBubble: Color(0xFFFFFFFF), // snowy white
          assistantText: Color(0xFF37474F), // dark slate for contrast
        );
    }
  }
}
