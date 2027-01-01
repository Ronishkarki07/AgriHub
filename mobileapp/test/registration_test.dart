import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobileapp/models/registration.dart';
import 'package:mobileapp/screens/auth/registration_form.dart';

void main() {
  test('Password includes uppercase, number and symbol at 8–16 characters', () {
    for (final value in [
      'Ab1!xyz',
      'abcdefgh1!',
      'Abcdefgh!',
      'Abcdefg1',
      'Abcd 123',
      'Garden#3123456789',
    ]) {
      expect(RegistrationRules.password(value), isNotNull);
    }
    for (final value in ['Garden#3', 'Garden#312345678', 'FARMER_1']) {
      expect(RegistrationRules.password(value), isNull);
    }
  });

  test('Name, email, phone and age are required and validated', () {
    expect(RegistrationRules.name('  '), isNotNull);
    expect(RegistrationRules.email('aa@bb'), isNotNull);
    for (final value in [null, '', '  ', '1234567890']) {
      expect(RegistrationRules.phone(value), isNotNull);
    }
    expect(RegistrationRules.phone('+977 9841-234567'), isNull);
    for (final value in ['', '-1', '20.4', '0', 'eleven']) {
      expect(RegistrationRules.age(value), isNotNull);
    }
  });

  testWidgets('Confirmation is required and an empty farm is omitted', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Map<String, dynamic>? submitted;
    await tester.pumpWidget(
      MaterialApp(
        home: RegistrationForm(
          role: AccountRole.farmer,
          busy: false,
          changeRole: (_) {},
          login: () {},
          submit: (email, password, details) {
            submitted = details.toJson(email, password);
          },
        ),
      ),
    );
    Future<void> enter(String label, String value) async {
      final input = find.byKey(ValueKey(label));
      await tester.ensureVisible(input);
      await tester.enterText(input, value);
    }

    Future<void> create() async {
      final button = find.text('Create Account');
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    await enter('Full name', ' Maya ');
    await enter('Email address', 'Maya@example.org');
    await enter('Age', '29');
    await enter('Password', 'Sample#3');
    await create();
    expect(find.text('Confirm your password.'), findsOneWidget);
    expect(submitted, isNull);
    await enter('Confirm password', 'Sample#4');
    await create();
    expect(find.text('Passwords do not match.'), findsOneWidget);
    expect(submitted, isNull);
    await enter('Confirm password', 'Sample#3');
    await create();
    expect(find.text('Enter your phone number.'), findsOneWidget);
    expect(submitted, isNull);
    await enter('Phone number', '9841234567');
    await create();
    expect(submitted, {
      'displayName': 'Maya',
      'age': 29,
      'email': 'maya@example.org',
      'phone': '9841234567',
      'role': 'FARMER',
      'password': 'Sample#3',
      'confirmPassword': 'Sample#3',
    });
  });
}
