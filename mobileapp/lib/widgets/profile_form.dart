import 'package:material_ui/material_ui.dart';
import 'package:mobileapp/models/farmer_profile.dart';
import 'package:mobileapp/services/interfaces/profile_service.dart';
import 'farmer_page.dart';
import 'form_widgets.dart';

class ProfileForm extends StatefulWidget {
  final FarmerProfile profile;
  final ProfileService service;
  final ValueChanged<FarmerProfile> onSaved;
  final VoidCallback onCancel;

  const ProfileForm({
    super.key,
    required this.profile,
    required this.service,
    required this.onSaved,
    required this.onCancel,
  });

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  late final name = TextEditingController(text: widget.profile.displayName);
  late final farm = TextEditingController(text: widget.profile.farm);
  late final district = TextEditingController(text: widget.profile.district);
  bool saving = false;

  @override
  void dispose() {
    name.dispose();
    farm.dispose();
    district.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (name.text.trim().isEmpty) {
      showError(context, 'Enter your full name.');
      return;
    }
    setState(() => saving = true);
    try {
      final updated = await widget.service.updateProfile(
        displayName: name.text.trim(),
        farm: farm.text.trim(),
        district: district.text.trim(),
      );
      if (mounted) widget.onSaved(updated);
    } catch (error) {
      if (mounted) showError(context, error);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return panel([
      heading('Farm & Contact Information'),
      field('Full name', name),
      const SizedBox(height: 16),
      field('Farm name (optional)', farm),
      const SizedBox(height: 16),
      field('Farm location (optional)', district),
      const SizedBox(height: 12),
      detail('Farmer code', widget.profile.code),
      if (saving)
        const LinearProgressIndicator()
      else
        action('Save profile', save),
      if (widget.profile.displayName != null)
        TextButton(
          onPressed: saving ? null : widget.onCancel,
          child: const Text('Cancel'),
        ),
    ]);
  }
}
