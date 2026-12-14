
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jashus_little_world/main.dart';

void main() {
  testWidgets('Jashu app launches successfully', (tester) async {
    await tester.pumpWidget(const JashuApp());

    expect(
      find.text("🌈 Jashu's Little World"),
      findsOneWidget,
    );

    expect(
      find.text("🎨 Magic Coloring"),
      findsOneWidget,
    );

    expect(
      find.text("🎵 Nursery Rhymes"),
      findsOneWidget,
    );

    expect(
      find.text("🧩 Play & Learn"),
      findsOneWidget,
    );
  });

  testWidgets('Coloring screen opens successfully', (tester) async {
    await tester.pumpWidget(const JashuApp());

    await tester.tap(find.text("🎨 Magic Coloring"));
    await tester.pumpAndSettle();

    expect(
      find.text("Draw something beautiful! 🌈"),
      findsOneWidget,
    );
  });
}
