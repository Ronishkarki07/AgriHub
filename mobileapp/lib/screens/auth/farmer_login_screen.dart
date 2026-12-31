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
  final FarmerSession Function(String email, String password) createSession;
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
  final email = TextEditingController();
  final password = TextEditingController();
  late AccountRole role = widget.initialRole;
  bool registering = false;
  bool busy = false;
  bool hidePassword = true;
  bool remember = true;

  @override
  void initState() {
    super.initState();
    restoreEmail();
  }

  Future<void> restoreEmail() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted || email.text.isNotEmpty) return;
      email.text = prefs.getString('loginEmail') ?? '';
    } catch (_) {
      // Local storage can be unavailable in private browsing.
    }
  }

  Future<void> rememberEmail(String address) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (remember) {
        await prefs.setString('loginEmail', address);
      } else {
        await prefs.remove('loginEmail');
      }
    } catch (_) {
      // Remembering an address is optional for sign-in.
    }
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void signIn() {
    if (form.currentState!.validate()) authenticate(email.text, password.text);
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
        email.text = address;
        setState(() => registering = false);
      }
      final profile = await api.getProfile();
      if (!mounted) return;
      if (profile.role != role) {
        showError(
          context,
          'Choose the ${profile.role.label} role to sign in with this email.',
        );
        return;
      }
      if (details == null) await rememberEmail(address);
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
      if (mounted && !remember) email.clear();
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
              const SizedBox(height: 4),
              Text('${role.label} Account', style: body(bold: true)),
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
          onTap: () {
            setState(() => remember = !remember);
            if (!remember) rememberEmail('');
          },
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
          changeRole: (value) => setState(() => role = value),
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
        authHeader('Change Role', () => Navigator.pop(context)),
        const SizedBox(height: 24),
        roleBanner(),
        const SizedBox(height: 24),
        authTitle(
          'Welcome back',
          'Sign in with your registered email address.',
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
                  'Email address',
                  email,
                  icon: 'user',
                  hint: 'sita@email.com',
                  validate: RegistrationRules.email,
                  keyboard: TextInputType.emailAddress,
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
