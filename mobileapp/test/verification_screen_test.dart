import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobileapp/models/document_image.dart';
import 'package:mobileapp/models/farmer_profile.dart';
import 'package:mobileapp/screens/farmer/verification_screen.dart';
import 'package:mobileapp/services/interfaces/verification_service.dart';

FarmerProfile sampleProfile(String status) {
  return FarmerProfile.fromJson({
    'code': 'AH-01',
    'email': 'demo@example.org',
    'displayName': 'Demo Farmer',
    'district': 'Kavre',
    'farm': 'Demo Farm',
    'card': 'K-1',
    'status': status,
    'reason': status == 'Rejected' ? 'Retake the photo' : null,
  });
}

class TestVerificationService implements VerificationService {
  @override
  Future<FarmerProfile> getProfile() async => sampleProfile('Approved');

  @override
  Future<FarmerProfile> submitDocuments({
    required String card,
    required DocumentImage kisan,
    required DocumentImage citizenshipFront,
    required DocumentImage citizenshipBack,
  }) async {
    expect(card, 'K-1');
    expect(kisan.name, 'kisan.png');
    expect(citizenshipFront.name, 'front.png');
    expect(citizenshipBack.name, 'back.png');
    return sampleProfile('Pending');
  }
}

void main() {
  testWidgets('Farmer can correct a rejection and refresh the decision', (
    tester,
  ) async {
    final images = [
      DocumentImage('kisan.png', Uint8List.fromList([1])),
      DocumentImage('front.png', Uint8List.fromList([2])),
      DocumentImage('duplicate.png', Uint8List.fromList([2])),
      DocumentImage('back.png', Uint8List.fromList([3])),
    ];
    final changes = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: VerificationScreen(
          profile: sampleProfile('Rejected'),
          service: TestVerificationService(),
          chooseImage: () async => images.removeAt(0),
          onChanged: (profile) => changes.add(profile.status),
        ),
      ),
    );
    expect(find.text('Retake the photo'), findsOneWidget);

    Future<void> tap(String label) async {
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await tap('Kisan Card · Choose image');
    await tap('Citizenship front · Choose image');
    await tap('Resubmit for review');
    expect(find.textContaining('both sides'), findsOneWidget);
    expect(changes, isEmpty);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tap('Citizenship back · Choose image');
    await tap('Resubmit for review');
    expect(find.textContaining('different photo'), findsOneWidget);
    expect(changes, isEmpty);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tap('Citizenship back · duplicate.png');
    await tap('Resubmit for review');
    expect(find.text('Verification Pending'), findsOneWidget);
    expect(find.text('Resubmit for review'), findsNothing);

    await tester.tap(find.byTooltip('Refresh status'));
    await tester.pumpAndSettle();
    expect(find.text('Verification Approved'), findsOneWidget);
    expect(changes, ['Pending', 'Approved']);
  });
}
