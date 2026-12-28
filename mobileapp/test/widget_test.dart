import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobileapp/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Onboarding opens both roles and signup', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const AgriHubApp());
    expect(find.text('AgriHub'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    Future<void> tap(String name) async {
      final target = find.text(name);
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tester.scrollUntilVisible(find.text('Get started'), 180);
    await tap('Get started');
    await tap('Continue as Consumer');
    await tap('Continue to Login as Consumer');
    expect(find.text('Consumer Account'), findsOneWidget);
    await tap('Create an account');
    expect(find.text('Farm name (optional)'), findsNothing);
    await tap('Farmer');
    expect(find.text('Farm name (optional)'), findsOneWidget);
    await tap('Login');
    expect(find.text('Farmer Account'), findsOneWidget);
  });
}
