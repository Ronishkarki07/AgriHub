import 'package:mobileapp/models/farmer_profile.dart';

abstract interface class ProfileService {
  Future<FarmerProfile> getProfile();

  Future<FarmerProfile> updateProfile({
    required String displayName,
    required String farm,
    required String district,
  });
}
