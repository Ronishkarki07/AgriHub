import 'registration.dart';

class FarmerProfile {
  final String code;
  final String email;
  final String? displayName;
  final int? age;
  final AccountRole role;
  final String? district;
  final String? farm;
  final String status;
  final String? card;
  final String? submittedAt;
  final int documentCount;
  final String? reason;

  FarmerProfile.fromJson(Map<String, dynamic> json)
    : code = json['code'],
      email = json['email'],
      displayName = json['displayName'],
      age = json['age'],
      role = json['role'] == 'CONSUMER'
          ? AccountRole.consumer
          : AccountRole.farmer,
      district = json['district'],
      farm = json['farm'],
      status = json['status'],
      card = json['card'],
      submittedAt = json['submittedAt'],
      documentCount =
          json['documentCount'] ?? (json['submittedAt'] == null ? 0 : 2),
      reason = json['reason'];

  bool get canEdit => status == 'Unsubmitted' || status == 'Rejected';
}
