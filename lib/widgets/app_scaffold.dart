import 'package:flutter/material.dart';
import 'package:term_project/animations/seasonbackground.dart';
import 'package:term_project/models/season.dart';

class AppScaffold extends StatelessWidget {
  final Season season;
  final Widget body;
  final Widget? bottomNavigationBar;

  const AppScaffold({
    Key? key,
    required this.season,
    required this.body,
    this.bottomNavigationBar,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SeasonBackground(season: season, child: body),
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}
