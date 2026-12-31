import 'package:material_ui/material_ui.dart';
import 'package:mobileapp/constants/colors.dart';
import 'package:mobileapp/models/farmer_profile.dart';
import 'package:mobileapp/services/interfaces/profile_service.dart';
import 'package:mobileapp/services/interfaces/product_service.dart';
import 'package:mobileapp/services/interfaces/verification_service.dart';
import 'package:mobileapp/widgets/farmer_page.dart';
import 'package:mobileapp/widgets/form_widgets.dart';
import 'package:mobileapp/widgets/profile_form.dart';
import 'package:mobileapp/widgets/brand.dart';
import 'package:mobileapp/models/registration.dart';
import 'products_screen.dart';
import 'verification_screen.dart';

class FarmerProfileScreen extends StatefulWidget {
  final FarmerProfile profile;
  final ProfileService profileService;
  final VerificationService verificationService;
  final ProductService productService;

  const FarmerProfileScreen({
    super.key,
    required this.profile,
    required this.profileService,
    required this.verificationService,
    required this.productService,
  });

  @override
  State<FarmerProfileScreen> createState() => _FarmerProfileScreenState();
}

class _FarmerProfileScreenState extends State<FarmerProfileScreen> {
  late FarmerProfile profile = widget.profile;
  late bool editing = profile.displayName == null;
  bool busy = false;

  void showProfile(FarmerProfile updated) {
    setState(() {
      profile = updated;
      editing = false;
    });
  }

  Future<void> refresh() async {
    setState(() => busy = true);
    try {
      final updated = await widget.profileService.getProfile();
      if (mounted) showProfile(updated);
    } catch (error) {
      if (mounted) showError(context, error);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void openVerification() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VerificationScreen(
          profile: profile,
          service: widget.verificationService,
          onChanged: showProfile,
        ),
      ),
    );
  }

  bool get farmer => profile.role == AccountRole.farmer;

  void openTab(String label) {
    if (label == 'Profile') {
      refresh();
    } else if (label == 'Products') {
      if (profile.status != 'Approved') {
        openVerification();
        showError(
          context,
          'Farmer verification is required to publish products.',
        );
        return;
      }
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProductsScreen(service: widget.productService),
        ),
      );
    } else {
      unavailable(label);
    }
  }

  void unavailable(String name) {
    showError(context, '$name is not available in this build.');
  }

  void editProfile() {
    if (profile.canEdit) {
      setState(() => editing = true);
    } else {
      showError(
        context,
        'Profile details are locked while verification is pending or approved.',
      );
    }
  }

  Widget summary() {
    final verified = profile.status == 'Approved';
    return panel([
      Row(
        children: [
          const SizedBox(width: 80),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(profile.displayName ?? 'Account', style: titleStyle(18)),
                if (profile.farm != null)
                  Text(profile.farm!, style: body(color: muted)),
                if (farmer)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: verified
                          ? const Color(0xffc7ffc3)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (verified) ...[
                          graphic('verified'),
                          const SizedBox(width: 4),
                        ],
                        Flexible(
                          child: Text(
                            verified
                                ? 'Verified Farmer'
                                : profile.status == 'Unsubmitted'
                                ? 'Not verified'
                                : 'Verification ${profile.status}',
                            style: body(
                              size: 11,
                              bold: true,
                              color: const Color(0xff002105),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ]);
  }

  Widget menuItem(String icon, String label, VoidCallback tap) {
    return InkWell(
      onTap: tap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            graphic(icon),
            const SizedBox(width: 8),
            Expanded(child: Text(label, style: body())),
            graphic('kNext'),
          ],
        ),
      ),
    );
  }

  Widget get navigation => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: AppColors.divider)),
    ),
    child: Row(
      children: [
        for (final label in [
          'Dashboard',
          'Products',
          'Orders',
          'Earnings',
          'Profile',
        ])
          Expanded(
            child: InkWell(
              onTap: () => openTab(label),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  graphic(label.toLowerCase()),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: body(
                        size: 11,
                        bold: true,
                        color: label == 'Profile' ? green : muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    const divider = Divider(height: 1, thickness: 1, color: Color(0x4dbfc9bf));
    return FarmerPage(
      title: '${profile.role.label} Profile',
      busy: busy,
      onRefresh: editing ? null : refresh,
      navigation: farmer && !editing ? navigation : null,
      actions: [
        if (!editing && farmer)
          InkWell(
            onTap: editProfile,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.outline),
              ),
              child: Row(
                children: [
                  graphic('edit'),
                  const SizedBox(width: 4),
                  Text(
                    'Edit Profile',
                    style: body(size: 12, bold: true, color: green),
                  ),
                ],
              ),
            ),
          ),
      ],
      children: [
        if (editing)
          ProfileForm(
            profile: profile,
            service: widget.profileService,
            onSaved: showProfile,
            onCancel: () => setState(() => editing = false),
          )
        else ...[
          summary(),
          panel([
            heading(
              farmer ? 'Farm & Contact Information' : 'Contact Information',
            ),
            if (farmer) ...[
              detail('Farm Location', profile.district, padding: 4),
              divider,
              const SizedBox(height: 8),
            ],
            detail('Age', profile.age?.toString(), mono: true, padding: 4),
            divider,
            const SizedBox(height: 8),
            detail('Email', profile.email, padding: 4),
          ]),
          if (farmer)
            panel([
              menuItem('verification', 'Farmer Verification', openVerification),
              divider,
              menuItem(
                'card',
                'Kisan Card & Fertilizer',
                () => unavailable('Fertilizer tracking'),
              ),
              divider,
              menuItem(
                'notices',
                'Government Notices',
                () => unavailable('Government Notices'),
              ),
              divider,
              menuItem(
                'complaints',
                'Order Complaints',
                () => unavailable('Order Complaints'),
              ),
            ], padding: EdgeInsets.zero),
        ],
        Center(child: link('Sign out', () => Navigator.pop(context))),
      ],
    );
  }
}
