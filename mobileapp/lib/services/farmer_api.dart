import 'package:mobileapp/models/registration.dart';
import 'dart:convert';
import 'package:mobileapp/models/document_image.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:mobileapp/models/farmer_profile.dart';

import 'interfaces/farmer_session.dart';

class FarmerApi implements FarmerSession {
  final String email;
  final String password;

  FarmerApi(this.email, this.password);

  String get baseUrl {
    const configured = String.fromEnvironment('API_URL');
    if (configured.isNotEmpty) return configured;
    if (kIsWeb) return Uri.base.origin;
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://127.0.0.1:8080';
  }

  Uri endpoint(String path) {
    final url = Uri.parse('$baseUrl/api/farmer/$path');
    if (kReleaseMode && url.scheme != 'https') {
      throw 'Configure an HTTPS API_URL for release.';
    }
    return url;
  }

  @override
  Future<void> register(Registration details) async {
    final request = http.Request('POST', endpoint('register'));
    request.headers['Content-Type'] = 'application/json';
    request.bodyBytes = utf8.encode(
      jsonEncode(details.toJson(email, password)),
    );
    await _send(request, registration: true);
  }

  @override
  Future<FarmerProfile> getProfile() async {
    final request = http.Request('GET', endpoint('me'));
    return FarmerProfile.fromJson(await _send(request));
  }

  @override
  Future<FarmerProfile> updateProfile({
    required String displayName,
    required String farm,
    required String district,
  }) async {
    final request = http.Request('PUT', endpoint('me'));
    request.headers['Content-Type'] = 'application/json';
    request.bodyBytes = utf8.encode(
      jsonEncode({
        'displayName': displayName,
        'farm': farm,
        'district': district,
      }),
    );
    return FarmerProfile.fromJson(await _send(request));
  }

  @override
  Future<FarmerProfile> submitDocuments({
    required String card,
    required DocumentImage kisan,
    required DocumentImage citizenshipFront,
    required DocumentImage citizenshipBack,
  }) async {
    final request = http.MultipartRequest('POST', endpoint('verification'));
    request.fields['card'] = card;
    request.files.add(_imagePart('kisan', kisan));
    request.files.add(_imagePart('citizenshipFront', citizenshipFront));
    request.files.add(_imagePart('citizenshipBack', citizenshipBack));
    return FarmerProfile.fromJson(await _send(request));
  }

  http.MultipartFile _imagePart(String key, DocumentImage file) {
    return http.MultipartFile.fromBytes(key, file.bytes, filename: file.name);
  }

  Future<Map<String, dynamic>> _send(
    http.BaseRequest request, {
    bool registration = false,
  }) async {
    request.headers['X-AgriHub-Client'] = 'flutter';
    request.headers['Accept'] = 'application/json';
    if (!registration) {
      final credentials = base64Encode(utf8.encode('$email:$password'));
      request.headers['Authorization'] = 'Basic $credentials';
    }

    final stream = await request.send().timeout(const Duration(seconds: 40));
    final response = await http.Response.fromStream(stream);
    switch (response.statusCode) {
      case 200:
        if (response.bodyBytes.isEmpty) return {};
        return jsonDecode(utf8.decode(response.bodyBytes));
      case 400:
        if (registration) throw 'Check your name, email, age and password.';
        if (request is http.MultipartRequest) {
          throw 'Check the card ID and choose three different JPG or PNG images up to 20 MP each.';
        }
        throw 'Check your profile details.';
      case 401:
      case 403:
        throw 'Check your farmer email and password.';
      case 409:
        if (registration) throw 'Email already registered. Sign in instead.';
        throw 'Status changed. Refresh your profile.';
      case 413:
        throw 'Each image must be 5 MB or smaller.';
      default:
        throw 'AgriHub could not complete your request. Try again.';
    }
  }
}
