import 'package:flutter/foundation.dart' show listEquals;
import 'package:mobileapp/models/document_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobileapp/models/farmer_profile.dart';
import 'package:mobileapp/services/document_picker.dart';
import 'package:mobileapp/services/interfaces/verification_service.dart';
import 'package:mobileapp/widgets/farmer_page.dart';
import 'package:mobileapp/widgets/brand.dart';
import 'package:mobileapp/constants/colors.dart';
import 'package:mobileapp/widgets/form_widgets.dart';
import 'package:mobileapp/widgets/verification_status.dart';

class VerificationScreen extends StatefulWidget {
  final FarmerProfile profile;
  final VerificationService service;
  final ValueChanged<FarmerProfile> onChanged;
  final Future<DocumentImage?> Function() chooseImage;

  const VerificationScreen({
    super.key,
    required this.profile,
    required this.service,
    required this.onChanged,
    this.chooseImage = pickDocument,
  });

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  late FarmerProfile profile = widget.profile;
  late final card = TextEditingController(text: profile.card);
  DocumentImage? kisan;
  DocumentImage? citizenshipFront;
  DocumentImage? citizenshipBack;
  bool busy = false;
  bool replacing = false;

  @override
  void dispose() {
    card.dispose();
    super.dispose();
  }

  Future<void> run(Future<void> Function() task) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await task();
    } catch (error) {
      if (mounted) showError(context, error);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void update(FarmerProfile updated) {
    if (!mounted) return;
    profile = updated;
    card.text = profile.card ?? '';
    kisan = null;
    citizenshipFront = null;
    citizenshipBack = null;
    widget.onChanged(updated);
  }

  Future<void> refresh() async {
    final fresh = await widget.service.getProfile();
    if (!mounted) return;
    profile = fresh;
    widget.onChanged(fresh);
  }

  Future<void> submit() async {
    if (card.text.trim().isEmpty || card.text.trim().length > 80) {
      throw 'Enter your Kisan Card ID (up to 80 characters).';
    }
    if (kisan == null || citizenshipFront == null || citizenshipBack == null) {
      throw 'Choose your Kisan Card and both sides of your citizenship certificate.';
    }
    if (listEquals(citizenshipFront!.bytes, citizenshipBack!.bytes) ||
        listEquals(kisan!.bytes, citizenshipFront!.bytes) ||
        listEquals(kisan!.bytes, citizenshipBack!.bytes)) {
      throw 'Choose a different photo for each upload.';
    }
    final result = await widget.service.submitDocuments(
      card: card.text.trim(),
      kisan: kisan!,
      citizenshipFront: citizenshipFront!,
      citizenshipBack: citizenshipBack!,
    );
    replacing = false;
    update(result);
  }

  Widget uploadButton(
    String label,
    DocumentImage? current,
    ValueChanged<DocumentImage> select,
  ) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        backgroundColor: const Color(0x33a8f3c2),
        side: const BorderSide(color: green),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      icon: graphic('upload'),
      label: Text(
        '$label · ${current?.name ?? "Choose image"}',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: body(size: 12, color: green, bold: true),
      ),
      onPressed: () => run(() async {
        final file = await widget.chooseImage();
        if (file != null && mounted) select(file);
      }),
    );
  }

  final documentStyle = OutlinedButton.styleFrom(
    minimumSize: const Size.fromHeight(38),
    foregroundColor: green,
    side: const BorderSide(color: AppColors.outline),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    textStyle: body(size: 12, bold: true),
  );

  Widget documents() => panel([
    heading('Submitted Documents'),
    Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          graphic('card'),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Text(
                  profile.documentCount == 3
                      ? 'Kisan Card & Citizenship (front and back)'
                      : 'Kisan Card & Citizenship (one side)',
                  style: body(size: 12, bold: true),
                ),
                Text(
                  'Submitted ${profile.submittedAt!.split("T").first}',
                  style: body(size: 12, color: muted),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${profile.documentCount} files',
              style: body(size: 11, color: green, bold: true),
            ),
          ),
        ],
      ),
    ),
    const SizedBox(height: 8),
    if (profile.status == 'Approved')
      OutlinedButton.icon(
        style: documentStyle,
        icon: graphic('upload'),
        onPressed: () => setState(() => replacing = !replacing),
        label: Text(replacing ? 'Cancel replacement' : 'Replace documents'),
      )
    else
      OutlinedButton.icon(
        style: documentStyle,
        icon: const Icon(Icons.refresh, size: 20),
        onPressed: () => run(refresh),
        label: const Text('Refresh verification status'),
      ),
  ]);

  @override
  Widget build(BuildContext context) {
    final firstSubmission = profile.status == 'Unsubmitted';
    return FarmerPage(
      title: 'Farmer Verification',
      back: true,
      busy: busy,
      onRefresh: () => run(refresh),
      actions: [
        IconButton(
          style: IconButton.styleFrom(
            minimumSize: const Size.square(36),
            padding: EdgeInsets.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          tooltip: 'Refresh status',
          onPressed: busy ? null : () => run(refresh),
          icon: const Icon(Icons.refresh, size: 20, color: green),
        ),
        brandMark(),
      ],
      children: [
        VerificationStatus(profile: profile),
        panel([
          heading('Personal & Farm Details'),
          detail('Farmer Name', profile.displayName, padding: 4),
          const SizedBox(height: 4),
          detail('Farm Name', profile.farm, padding: 4),
          const SizedBox(height: 4),
          detail('Kisan Card ID', profile.card, mono: true, padding: 4),
        ]),
        if (profile.submittedAt != null) documents(),
        if (profile.canEdit || (profile.status == 'Approved' && replacing))
          panel([
            heading(firstSubmission ? 'Upload documents' : 'Replace documents'),
            if (replacing)
              Text(
                'Submitting new documents restarts verification.',
                style: body(color: muted),
              ),
            field('Kisan Card ID', card, hint: 'e.g., KISAN-KAV-04821'),
            const SizedBox(height: 12),
            Text(
              'Choose three different JPG or PNG images, up to 5 MB each.',
              style: body(size: 12, color: muted),
            ),
            const SizedBox(height: 12),
            uploadButton('Kisan Card', kisan, (file) => kisan = file),
            const SizedBox(height: 12),
            uploadButton(
              'Citizenship front',
              citizenshipFront,
              (file) => citizenshipFront = file,
            ),
            const SizedBox(height: 12),
            uploadButton(
              'Citizenship back',
              citizenshipBack,
              (file) => citizenshipBack = file,
            ),
            const SizedBox(height: 16),
            action(
              firstSubmission ? 'Submit for review' : 'Resubmit for review',
              () => run(submit),
            ),
          ]),
      ],
    );
  }
}
