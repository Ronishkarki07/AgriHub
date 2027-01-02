import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobileapp/models/farmer_profile.dart';
import 'package:mobileapp/models/registration.dart';
import 'package:mobileapp/screens/auth/farmer_login_screen.dart';
import 'package:mobileapp/services/farmer_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginApi extends FarmerApi {
  LoginApi(super.identifier, super.password);

  AccountRole? selectedRole;

  @override
  Future<FarmerProfile> login(AccountRole role) async {
    selectedRole = role;
    return FarmerProfile.fromJson({
      'code': 'AH-TEST',
      'displayName': 'Test User',
      'email': 'test@example.org',
      'role': role.name.toUpperCase(),
      'status': 'Unsubmitted',
    });
  }
}

void main() {
  test('Account routes use the selected role', () {
    final api = FarmerApi('test@example.org', 'Sample#3');
    for (final path in ['register', 'login', 'me']) {
      expect(
        api.endpoint(path, role: AccountRole.consumer).path,
        '/api/customer/$path',
      );
      expect(
        api.endpoint(path, role: AccountRole.farmer).path,
        '/api/farmer/$path',
      );
    }
  });

  test('Both sign-in methods are validated before sending credentials', () {
    for (final input in [
      '9841234567',
      '+977 9841-234567',
      'sita@example.org',
    ]) {
      expect(RegistrationRules.login(input), isNull);
    }
    for (final input in ['', '98', '1234567890', 'wrong@', '--']) {
      expect(RegistrationRules.login(input), isNotNull);
    }
    const details = Registration(
      displayName: 'Sita',
      age: 24,
      confirmPassword: 'Sample#3',
      role: AccountRole.consumer,
      phone: '9841234567',
    );
    expect(
      details.toJson('sita@example.org', 'Sample#3')['phone'],
      '9841234567',
    );
  });

  testWidgets('Remember me isolates roles across sign-out and role changes', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'loginEmail': 'old@example.org',
      'loginIdentifier': 'previous@example.org',
    });
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final field = find.byKey(const ValueKey('Email or phone number'));
    String currentId() => tester.widget<TextFormField>(field).controller!.text;

    Future<void> open(AccountRole role) async {
      await tester.pumpWidget(
        MaterialApp(
          home: FarmerLoginScreen(
            key: UniqueKey(),
            initialRole: role,
            createSession: LoginApi.new,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tap(String label) async {
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    Future<void> signInAndOut(String id) async {
      await tester.enterText(field, id);
      await tester.enterText(
        find.byKey(const ValueKey('Password')),
        'Sample#3',
      );
      await tap('Login');
      await tap('Sign out');
      expect(find.text('Sample#3'), findsNothing);
    }

    await open(AccountRole.farmer);
    expect(currentId(), isEmpty);
    await signInAndOut('farmer@example.org');
    expect(currentId(), 'farmer@example.org');

    await open(AccountRole.consumer);
    expect(currentId(), isEmpty);
    await signInAndOut('9841234567');
    expect(currentId(), '9841234567');

    await open(AccountRole.farmer);
    expect(currentId(), 'farmer@example.org');
    await tap('Create an account');
    await tap('Consumer');
    await tap('Login');
    expect(currentId(), '9841234567');
    await tap('Remember me');
    await signInAndOut('9841234567');
    expect(currentId(), isEmpty);
    await open(AccountRole.consumer);
    expect(currentId(), isEmpty);
    await open(AccountRole.farmer);
    expect(currentId(), 'farmer@example.org');
  });

  for (final role in AccountRole.values) {
    testWidgets('${role.label} signs in with the selected role', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final consumer = role == AccountRole.consumer;
      tester.view.physicalSize = const Size(390, 884);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      late LoginApi session;
      await tester.pumpWidget(
        MaterialApp(
          home: FarmerLoginScreen(
            initialRole: role,
            createSession: (id, password) => session = LoginApi(id, password),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('${role.label} Account'), findsOneWidget);
      final identifier = consumer ? '9841234567' : 'sita@example.org';
      await tester.enterText(
        find.byKey(const ValueKey('Email or phone number')),
        identifier,
      );
      await tester.enterText(
        find.byKey(const ValueKey('Password')),
        'Sample#3',
      );
      await tester.tap(find.byTooltip('Show password'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Hide password'), findsOneWidget);
      if (!consumer) await tester.tap(find.text('Remember me'));
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();
      expect(session.identifier, identifier);
      expect(session.selectedRole, role);
      expect(find.text('${role.label} Profile'), findsOneWidget);
      expect(
        find.text('Farmer Verification'),
        consumer ? findsNothing : findsOneWidget,
      );
      final saved = await SharedPreferences.getInstance();
      expect(
        saved.getString('loginIdentifier.${role.name}'),
        consumer ? identifier : null,
      );
      expect(saved.getKeys().map(saved.get), isNot(contains('Sample#3')));
      await tester.ensureVisible(find.text('Sign out'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      expect(find.text('Sample#3'), findsNothing);
      expect(find.byTooltip('Show password'), findsOneWidget);
    });
  }
}
