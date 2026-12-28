import 'package:material_ui/material_ui.dart';
import 'package:mobileapp/models/registration.dart';
import 'package:mobileapp/services/farmer_api.dart';
import 'package:mobileapp/widgets/auth_layout.dart';
import 'package:mobileapp/widgets/brand.dart';
import 'package:mobileapp/widgets/form_widgets.dart';
import 'farmer_login_screen.dart';

class RoleScreen extends StatefulWidget {
  const RoleScreen({super.key});
  @override
  State<RoleScreen> createState() => _RoleScreenState();
}

class _RoleScreenState extends State<RoleScreen> {
  AccountRole role = AccountRole.farmer;

  Widget option(AccountRole choice) {
    final active = choice == role;
    final farmer = choice == AccountRole.farmer;
    return Align(
      alignment: Alignment.centerLeft,
      child: Semantics(
        selected: active,
        button: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => setState(() => role = choice),
          child: Container(
            constraints: BoxConstraints(maxWidth: farmer ? 344 : 349),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: active ? green : const Color(0x99bfc9bf),
                width: active ? 2 : 1,
              ),
              boxShadow: const [shadow],
            ),
            padding: const EdgeInsets.all(24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Color(farmer ? 0xffa8f3c2 : 0xff9ff39e),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: graphic(choice.name),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Continue as ${choice.label}',
                              style: titleStyle(16),
                            ),
                          ),
                          graphic(active ? 'checked' : 'unchecked'),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        farmer
                            ? 'List harvest produce, manage inventory, negotiate offers, and track payouts.'
                            : 'Browse fresh produce, negotiate fair prices, and order with local pickup or delivery.',
                        style: body(color: muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AuthLayout(
    footer: Column(
      children: [
        action('Continue to Login as ${role.label}', () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FarmerLoginScreen(
                createSession: FarmerApi.new,
                initialRole: role,
              ),
            ),
          );
        }, arrow: true),
        const SizedBox(height: 8),
        Text(
          'Your account role is verified securely upon sign-in.',
          style: body(size: 12, color: muted),
        ),
      ],
    ),
    children: [
      const SizedBox(height: 8),
      Row(
        children: [
          brandMark(36),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('AgriHub', style: titleStyle(16, color: green)),
                Text(
                  'Connecting Farmers with Consumers',
                  style: body(size: 12, color: muted),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 32),
      Padding(
        padding: const EdgeInsets.only(right: 50),
        child: authTitle(
          'Choose how you use AgriHub',
          'Select your role to continue to sign in or create an account.',
        ),
      ),
      const SizedBox(height: 24),
      option(AccountRole.farmer),
      const SizedBox(height: 16),
      option(AccountRole.consumer),
    ],
  );
}
