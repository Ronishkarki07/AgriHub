import 'package:material_ui/material_ui.dart';
import 'package:mobileapp/constants/colors.dart';
import 'package:mobileapp/models/farmer_profile.dart';
import 'brand.dart';
import 'form_widgets.dart';

class VerificationStatus extends StatelessWidget {
  final FarmerProfile profile;

  const VerificationStatus({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final status = profile.status;
    final message = switch (status) {
      'Approved' =>
        'Your Kisan Card and citizenship documents have been verified.',
      'Pending' =>
        'Your documents are under review. Refresh to check the decision.',
      'Rejected' => profile.reason ?? 'Please correct your documents.',
      _ => 'Submit your Kisan Card and both sides of your citizenship certificate for review.',
    };
    final color = switch (status) {
      'Approved' => const Color(0xffdaffd7),
      'Rejected' => const Color(0xffffdad6),
      'Pending' => const Color(0xffffefcd),
      _ => Colors.white,
    };
    return Column(
      children: [
        if (status != 'Unsubmitted')
          Container(
            padding: const EdgeInsets.all(4),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              spacing: 4,
              children: [
                for (final label in ['Pending', 'Approved', 'Rejected'])
                  Expanded(
                    child: Semantics(
                      selected: label == status,
                      child: Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: status == label ? Colors.white : null,
                        ),
                        child: Text(
                          label,
                          style: body(
                            size: 11,
                            bold: true,
                            color: label == status ? green : muted,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        panel([
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                switch (status) {
                  'Approved' => Icons.check_circle_outline,
                  'Rejected' => Icons.error_outline,
                  'Pending' => Icons.schedule,
                  _ => Icons.verified_user_outlined,
                },
                color: status == 'Rejected' ? const Color(0xff8e251d) : green,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      status == 'Unsubmitted'
                          ? 'Verify your farm'
                          : 'Verification $status',
                      style: titleStyle(16),
                    ),
                    Text(message, style: body(size: 12, color: muted)),
                  ],
                ),
              ),
            ],
          ),
        ], color: color),
      ],
    );
  }
}
