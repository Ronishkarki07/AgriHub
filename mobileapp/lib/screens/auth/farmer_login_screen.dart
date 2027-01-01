import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobileapp/constants/colors.dart';
import 'package:mobileapp/models/registration.dart';
import 'package:mobileapp/screens/farmer/farmer_profile_screen.dart';
import 'package:mobileapp/services/interfaces/farmer_session.dart';
import 'package:mobileapp/widgets/auth_layout.dart';
import 'package:mobileapp/widgets/brand.dart';
import 'package:mobileapp/widgets/farmer_page.dart';
import 'package:mobileapp/widgets/form_widgets.dart';
import 'registration_form.dart';

class FarmerLoginScreen extends StatefulWidget {
  final FarmerSession Function(String identifier, String password)
  createSession;
  final AccountRole initialRole;
  const FarmerLoginScreen({
    super.key,
    required this.createSession,
    this.initialRole = AccountRole.farmer,
  });

  @override
  State<FarmerLoginScreen> createState() => _FarmerLoginScreenState();
}

class _FarmerLoginScreenState extends State<FarmerLoginScreen> {
  final form = GlobalKey<FormState>();
  final identifier = TextEditingController();
  final password = TextEditingController();
  late AccountRole role = widget.initialRole;
  bool registering = false;
  bool busy = false;
  bool hidePassword = true;
  bool remember = true;

  String get identifierKey => 'loginIdentifier.${role.name}';
  String get rememberKey => 'rememberLogin.${role.name}';

  @override
  void initState() {
    super.initState();
    restoreIdentifier();
  }

  Future<void> restoreIdentifier() async {
    final selectedRole = role;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted || role != selectedRole) return;
      setState(() => remember = prefs.getBool(rememberKey) ?? true);
      if (remember && identifier.text.isEmpty) {
        identifier.text = prefs.getString(identifierKey) ?? '';
      }
      // The old shared entries have no trusted role, so never prefill from them.
      if (prefs.containsKey('loginEmail')) await prefs.remove('loginEmail');
      if (prefs.containsKey('loginIdentifier')) {
        await prefs.remove('loginIdentifier');
      }
    } catch (_) {
      // Local storage can be unavailable in private browsing.
    }
  }

  void changeRole(AccountRole next) {
    if (role == next) return;
    identifier.clear();
    password.clear();
    setState(() {
      role = next;
      remember = true;
      hidePassword = true;
    });
    restoreIdentifier();
  }

  Future<void> toggleRemember() async {
    final enabled = !remember;
    final key = identifierKey;
    final setting = rememberKey;
    setState(() => remember = enabled);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(setting, enabled);
      if (!enabled) await prefs.remove(key);
    } catch (_) {
      // Keep the current choice even when local storage is unavailable.
    }
  }

  Future<void> rememberIdentifier(String address) async {
    if (!remember) return;
    final key = identifierKey;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, address);
    } catch (_) {
      // Remembering an identifier is optional for sign-in.
    }
  }

  @override
  void dispose() {
    identifier.dispose();
    password.dispose();
    super.dispose();
  }

  void signIn() {
    if (form.currentState!.validate()) {
      authenticate(identifier.text, password.text);
    }
  }

  Future<void> authenticate(
    String input,
    String secret, [
    Registration? details,
  ]) async {
    if (busy) return;
    FocusScope.of(context).unfocus();
    setState(() => busy = true);
    final address = input.trim().toLowerCase();
    try {
      final api = widget.createSession(address, secret);
      if (details != null) {
        await api.register(details);
        if (!mounted) return;
        identifier.text = address;
        setState(() => registering = false);
      }
      final profile = await api.login(role);
      if (!mounted) return;
      if (profile.role != role) {
        showError(
          context,
          'Choose the ${profile.role.label} role to sign in with this account.',
        );
        return;
      }
      await rememberIdentifier(address);
      if (!mounted) return;
      password.clear();
      setState(() {
        hidePassword = true;
        busy = false;
      });
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FarmerProfileScreen(
            profileService: api,
            verificationService: api,
            productService: api,
            profile: profile,
          ),
        ),
      );
      if (mounted) identifier.text = remember ? address : '';
    } catch (error) {
      if (mounted) showError(context, error);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget roleBanner() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: const Color(0x80bfc9bf)),
      borderRadius: BorderRadius.circular(12),
      boxShadow: const [shadow],
    ),
    child: Row(
      children: [
        role == AccountRole.consumer ? graphic('basket') : graphic('tractor'),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Selected role', style: body(size: 12, color: muted)),
              const SizedBox(height: 2.5),
              Text('${role.label} Account', style: body(bold: true)),
              const SizedBox(height: 1.5),
            ],
          ),
        ),
        link('Switch', () => Navigator.pop(context), underline: true),
      ],
    ),
  );

  Widget rememberRow() => Wrap(
    alignment: WrapAlignment.spaceBetween,
    runSpacing: 8,
    spacing: 8,
    children: [
      Semantics(
        checked: remember,
        child: InkWell(
          onTap: toggleRemember,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 18,
                height: 18,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: remember ? green : Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: remember ? green : AppColors.outline,
                  ),
                ),
                child: remember ? graphic('tick') : null,
              ),
              const SizedBox(width: 6),
              Text('Remember me', style: body()),
            ],
          ),
        ),
      ),
      link(
        'Forgot password?',
        () => showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Forgot password?'),
            content: const Text(
              'Password reset by email is unavailable in this local build. Contact the project administrator for help.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    if (registering) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (popped, _) {
          if (!popped && !busy) setState(() => registering = false);
        },
        child: RegistrationForm(
          role: role,
          changeRole: changeRole,
          login: () => setState(() => registering = false),
          busy: busy,
          submit: authenticate,
        ),
      );
    }
    return AuthLayout(
      busy: busy,
      footer: accountLink('New to AgriHub?', 'Create an account', () {
        password.clear();
        setState(() => registering = true);
      }),
      children: [
        authHeader(
          'Change Role',
          () => Navigator.pop(context),
          icon: 'login_back',
        ),
        const SizedBox(height: 24),
        roleBanner(),
        const SizedBox(height: 24),
        authTitle(
          'Welcome back',
          'Sign in with your registered email or phone number.',
        ),
        const SizedBox(height: 24),
        Form(
          key: form,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                field(
                  'Email or phone number',
                  identifier,
                  icon: 'user',
                  hint: '98XXXXXXXX or sita@email.com',
                  validate: RegistrationRules.login,
                  keyboard: TextInputType.text,
                  autofill: const [AutofillHints.username],
                ),
                field(
                  'Password',
                  password,
                  icon: 'lock',
                  obscure: hidePassword,
                  hint: 'Enter your password',
                  autofill: const [AutofillHints.password],
                  onSubmitted: (_) => signIn(),
                  validate: (s) =>
                      s == null || s.isEmpty ? 'Enter your password.' : null,
                  suffix: IconButton(
                    padding: const EdgeInsets.only(top: 4),
                    tooltip: hidePassword ? 'Show password' : 'Hide password',
                    onPressed: () =>
                        setState(() => hidePassword = !hidePassword),
                    icon: hidePassword
                        ? graphic('eye')
                        : const Icon(Icons.visibility_off_outlined, size: 20),
                  ),
                ),
                rememberRow(),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: action(
                    busy ? 'Signing in…' : 'Login',
                    busy ? null : signIn,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
