import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:mobileapp/models/document_image.dart';
import 'package:mobileapp/models/farmer_profile.dart';
import 'package:mobileapp/models/product.dart';
import 'package:mobileapp/models/registration.dart';

import 'interfaces/farmer_session.dart';

class FarmerApi implements FarmerSession {
  final String identifier;
  final String password;
  AccountRole _role = AccountRole.farmer;

  FarmerApi(this.identifier, this.password);

  String get baseUrl {
    const configured = String.fromEnvironment('API_URL');
    if (configured.isNotEmpty) return configured;
    if (kIsWeb) return Uri.base.origin;
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://127.0.0.1:8080';
  }

  Uri endpoint(String path, {AccountRole role = AccountRole.farmer}) {
    final account = role == AccountRole.consumer ? 'customer' : 'farmer';
    final url = Uri.parse('$baseUrl/api/$account/$path');
    if (kReleaseMode && url.scheme != 'https') {
      throw 'Configure an HTTPS API_URL for release.';
    }
    return url;
  }

  @override
  Future<void> register(Registration details) async {
    final request = http.Request(
      'POST',
      endpoint('register', role: details.role),
    );
    request.headers['Content-Type'] = 'application/json';
    request.bodyBytes = utf8.encode(
      jsonEncode(details.toJson(identifier, password)),
    );
    await _send(request, registration: true);
  }

  @override
  Future<FarmerProfile> login(AccountRole role) async {
    final url = endpoint(
      'login',
      role: role,
    ).replace(queryParameters: {'role': role.name.toUpperCase()});
    final profile = FarmerProfile.fromJson(
      await _send(http.Request('POST', url)),
    );
    _role = profile.role;
    return profile;
  }

  @override
  Future<FarmerProfile> getProfile() async {
    final request = http.Request('GET', endpoint('me', role: _role));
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

  @override
  Future<List<Product>> myProducts() async {
    final request = http.Request('GET', endpoint('products'));
    final List<dynamic> rows = await _send(request);
    return rows.map((row) => Product.fromJson(row)).toList();
  }

  @override
  Future<Product> publishProduct({
    required String name,
    required String category,
    required String unit,
    required double price,
    required int stock,
  }) async {
    final request = http.Request('POST', endpoint('products'));
    request.headers['Content-Type'] = 'application/json';
    request.bodyBytes = utf8.encode(
      jsonEncode({
        'name': name,
        'category': category,
        'unit': unit,
        'price': price,
        'stock': stock,
      }),
    );
    return Product.fromJson(await _send(request));
  }

  @override
  Future<Product> updateProduct(
    int id, {
    required double price,
    required int stock,
  }) async {
    final request = http.Request('PUT', endpoint('products/$id'));
    request.headers['Content-Type'] = 'application/json';
    request.body = jsonEncode({'price': price, 'stock': stock});
    return Product.fromJson(await _send(request));
  }

  Future<dynamic> _send(
    http.BaseRequest request, {
    bool registration = false,
  }) async {
    request.headers['X-AgriHub-Client'] = 'flutter';
    request.headers['Accept'] = 'application/json';
    if (!registration) {
      final credentials = base64Encode(utf8.encode('$identifier:$password'));
      request.headers['Authorization'] = 'Basic $credentials';
    }

    final stream = await request.send().timeout(const Duration(seconds: 40));
    final response = await http.Response.fromStream(stream);
    final productRequest = request.url.pathSegments.contains('products');
    if (response.statusCode == 403 &&
        response.body.trim() == 'Invalid CORS request') {
      throw 'The server blocked this app address. Open the app on localhost and try again.';
    }
    if (registration &&
        (response.statusCode == 401 || response.statusCode == 403)) {
      throw 'The server blocked registration. Refresh the app and try again.';
    }
    switch (response.statusCode) {
      case 200:
      case 201:
        if (response.bodyBytes.isEmpty) return {};
        return jsonDecode(utf8.decode(response.bodyBytes));
      case 400:
        if (productRequest) throw 'Check the product details, price and stock.';
        if (registration) {
          throw 'Check your name, email, phone, age and password.';
        }
        if (request is http.MultipartRequest) {
          throw 'Check the card ID and choose three different JPG or PNG images up to 20 MP each.';
        }
        throw 'Check your profile details.';
      case 401:
        throw 'Check your email or phone number and password.';
      case 403:
        if (request.url.pathSegments.last == 'login') {
          throw 'Switch to the role you chose when creating this account.';
        }
        if (productRequest) {
          throw 'Check your verification status before managing products.';
        }
        throw 'Check your email or phone number and password.';
      case 404:
        if (productRequest) throw 'Product unavailable. Refresh your products.';
        throw 'Record not found.';
      case 409:
        if (productRequest) throw 'Product changed. Refresh your products.';
        if (registration) {
          throw 'Email or phone number already registered. Sign in instead.';
        }
        throw 'Status changed. Refresh your profile.';
      case 413:
        throw 'Each image must be 5 MB or smaller.';
      default:
        throw 'AgriHub could not complete your request. Try again.';
    }
  }
}
