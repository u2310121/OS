import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:term_project/main.dart'; // Import the main app

void main() {
  testWidgets('App loads', (WidgetTester tester) async {
    // Use the correct class name here
    await tester.pumpWidget(const UniversityPortalApp());

    expect(find.text('University Educational Portal'), findsOneWidget);
  });
}
