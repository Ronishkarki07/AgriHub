import 'package:material_ui/material_ui.dart';
import 'package:mobileapp/constants/colors.dart';
import 'package:mobileapp/models/registration.dart';
import 'package:mobileapp/widgets/auth_layout.dart';
import 'package:mobileapp/widgets/brand.dart';
import 'package:mobileapp/widgets/form_widgets.dart';

class RegistrationForm extends StatefulWidget {
  final AccountRole role;
  final ValueChanged<AccountRole> changeRole;
  final VoidCallback login;
  final void Function(String email, String password, Registration details)
  submit;
  final bool busy;

  const RegistrationForm({
    super.key,
    required this.role,
    required this.changeRole,
    required this.login,
    required this.submit,
    required this.busy,
  });
  @override
  State<RegistrationForm> createState() => _RegistrationFormState();
}

class _RegistrationFormState extends State<RegistrationForm> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final age = TextEditingController();
  final password = TextEditingController();
  final confirm = TextEditingController();
  final farm = TextEditingController();

  @override
  void dispose() {
    for (final field in [name, email, phone, age, password, confirm, farm]) {
      field.dispose();
    }
    super.dispose();
  }

  void register() {
    if (!form.currentState!.validate()) return;
    widget.submit(
      email.text,
      password.text,
      Registration(
        displayName: name.text,
        phone: phone.text,
        age: int.parse(age.text, radix: 10),
        confirmPassword: confirm.text,
        farm: farm.text,
        role: widget.role,
      ),
    );
  }

  Widget roleTab(AccountRole role) {
    final selected = role == widget.role;
    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        child: InkWell(
          onTap: () => widget.changeRole(role),
          child: Container(
            constraints: const BoxConstraints(minHeight: 32),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? Colors.white : null,
              borderRadius: BorderRadius.circular(6),
              boxShadow: selected ? const [shadow] : null,
            ),
            child: Text(
              role.label,
              style: body(
                size: 12,
                bold: true,
                color: selected ? green : muted,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final farmer = widget.role == AccountRole.farmer;
    return AuthLayout(
      busy: widget.busy,
      children: [
        authHeader('Back', widget.login),
        const SizedBox(height: 16),
        authTitle(
          'Create your account',
          'Register as a farmer or consumer using one shared form.',
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              roleTab(AccountRole.farmer),
              const SizedBox(width: 4),
              roleTab(AccountRole.consumer),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Form(
          key: form,
          autovalidateMode: AutovalidateMode.onUserInteractionIfError,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                field(
                  'Full name',
                  name,
                  hint: 'e.g., Ram Bahadur Thapa',
                  validate: RegistrationRules.name,
                  autofill: const [AutofillHints.name],
                ),
                field(
                  'Email address',
                  email,
                  hint: 'ram.thapa@email.com',
                  keyboard: TextInputType.emailAddress,
                  validate: RegistrationRules.email,
                  autofill: const [AutofillHints.email],
                ),
                field(
                  'Phone number',
                  phone,
                  hint: '9841XXXXXX',
                  keyboard: TextInputType.phone,
                  validate: RegistrationRules.phone,
                  autofill: const [AutofillHints.telephoneNumber],
                ),
                field(
                  'Age',
                  age,
                  hint: 'Age in years',
                  keyboard: TextInputType.number,
                  validate: RegistrationRules.age,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: field(
                            'Password',
                            password,
                            hint: '8–16 characters',
                            obscure: true,
                            validate: RegistrationRules.password,
                            autofill: const [AutofillHints.newPassword],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: field(
                            'Confirm password',
                            confirm,
                            hint: 'Re-enter',
                            obscure: true,
                            validate: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Confirm your password.';
                              }
                              if (value != password.text) {
                                return 'Passwords do not match.';
                              }
                              return null;
                            },
                            onSubmitted: farmer ? null : (_) => register(),
                            autofill: const [AutofillHints.newPassword],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      RegistrationRules.passwordHint,
                      style: body(size: 12, color: muted),
                    ),
                  ],
                ),
                if (farmer) ...[
                  Column(
                    children: [
                      const Divider(height: 1, color: AppColors.divider),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          graphic('tractor'),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              'Farm & Verification Details',
                              style: titleStyle(16),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  field(
                    'Farm name (optional)',
                    farm,
                    hint: 'e.g., Kisan Organic Farm',
                    validate: (s) => (s?.trim().length ?? 0) > 100
                        ? 'Use up to 100 characters.'
                        : null,
                    onSubmitted: (_) => register(),
                  ),
                  Text(
                    'After registration, upload your Kisan Card and both sides of your citizenship certificate from your profile.',
                    style: body(size: 12, color: muted),
                  ),
                ],
                action(
                  widget.busy ? 'Creating account…' : 'Create Account',
                  widget.busy ? null : register,
                ),
                accountLink('Already have an account?', 'Login', widget.login),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
