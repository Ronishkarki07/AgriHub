import 'package:mobileapp/models/document_image.dart';
import 'package:mobileapp/models/farmer_profile.dart';

abstract interface class VerificationService {
  Future<FarmerProfile> getProfile();

  Future<FarmerProfile> submitDocuments({
    required String card,
    required DocumentImage kisan,
    required DocumentImage citizenshipFront,
    required DocumentImage citizenshipBack,
  });
}
