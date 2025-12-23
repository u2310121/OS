import 'package:flutter/material.dart';
import 'package:term_project/animations/SnowfallBackground.dart';
import 'package:term_project/animations/autumn.dart';
import 'package:term_project/models/season.dart';

class SeasonBackground extends StatelessWidget {
  final Season season;
  final Widget child;

  const SeasonBackground({Key? key, required this.season, required this.child})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 🎨 Gradient background depending on season
        Container(
          decoration: BoxDecoration(gradient: _getSeasonGradient(season)),
        ),

        // 🍂 Seasonal animation
        if (season == Season.autumn) const FallingLeavesBackground(),
        if (season == Season.winter) FallingSnowBackground(),
        // if (season == Season.spring) BlossomsBackground(),
        // if (season == Season.summer) SunraysBackground(),

        // Main content
        child,
      ],
    );
  }

  LinearGradient _getSeasonGradient(Season season) {
    switch (season) {
      case Season.autumn:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFB3E5FC), // light sky blue
            Color(0xFFFFF8E1), // warm cream
          ],
        );
      case Season.winter:
        return const LinearGradient(
          colors: [Color.fromARGB(255, 152, 216, 243), Colors.white],
        );
      // case Season.spring:
      //   return const LinearGradient(colors: [Colors.greenAccent, Colors.pinkAccent]);
      // case Season.summer:
      //   return const LinearGradient(colors: [Colors.blue, Colors.orangeAccent]);
    }
  }
}
