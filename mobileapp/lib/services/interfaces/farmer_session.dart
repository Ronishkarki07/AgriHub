import 'package:mobileapp/models/registration.dart';
import 'profile_service.dart';
import 'verification_service.dart';

// A signed-in farmer can manage a profile and submit documents.
abstract interface class FarmerSession
    implements ProfileService, VerificationService {
  Future<void> register(Registration details);
}
