import 'package:flutter_test/flutter_test.dart';
import 'package:jashus_little_world/main.dart';

void main() {
  testWidgets('Home screen shows main navigation', (tester) async {
    await tester.pumpWidget(const JashuApp());
    expect(find.text('Videos'), findsOneWidget);
    expect(find.text('Color'), findsOneWidget);
    expect(find.text('Rhymes'), findsOneWidget);
  });
}
