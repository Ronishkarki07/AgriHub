import 'package:mobileapp/models/farmer_profile.dart';
import 'package:mobileapp/models/registration.dart';
import 'product_service.dart';
import 'profile_service.dart';
import 'verification_service.dart';

abstract interface class FarmerSession
    implements ProfileService, VerificationService, ProductService {
  Future<FarmerProfile> login(AccountRole role);
  Future<void> register(Registration details);
}
