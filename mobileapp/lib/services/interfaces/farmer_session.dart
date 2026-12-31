import 'package:mobileapp/models/registration.dart';
import 'product_service.dart';
import 'profile_service.dart';
import 'verification_service.dart';

abstract interface class FarmerSession
    implements ProfileService, VerificationService, ProductService {
  Future<void> register(Registration details);
}
