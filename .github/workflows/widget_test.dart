import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jashus_little_world/main.dart';

void main() {
  testWidgets('Welcome screen displays preschool activities', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: WelcomePage())));
    expect(find.text('Pick an adventure'), findsOneWidget);
    expect(find.text('Magic Colors'), findsOneWidget);
    expect(find.text('Sing Along'), findsOneWidget);
  });
}
