import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jashus_little_world/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Jashu home shows the five main adventures', (tester) async {
    await tester.pumpWidget(const JashuApp());
    await tester.pumpAndSettle();
    expect(find.text("Jashu's Little World"), findsOneWidget);
    expect(find.text('Little Reels'), findsOneWidget);
    expect(find.text('Magic Colors'), findsOneWidget);
    expect(find.text('Ready to learn and play?'), findsOneWidget);
  });
}
