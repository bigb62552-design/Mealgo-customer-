import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/customer_account.dart';

class CustomerAccountApi {
  CustomerAccountApi({
    required this.accessToken,
    http.Client? client,
    String? baseUrl,
  })  : _client = client ?? http.Client(),
        _baseUrl = (baseUrl ?? const String.fromEnvironment(
          'MEALGO_API_BASE_URL',
          defaultValue: 'http://10.0.2.2:3000/api/v1',
        )).replaceFirst(RegExp(r'/+$'), '');

  final String accessToken;
  final http.Client _client;
  final String _baseUrl;

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      };

  Future<CustomerProfile> fetchProfile() async {
    final body = await _request('GET', '/customers/me');
    return CustomerProfile.fromJson(_object(body['data']));
  }

  Future<CustomerProfile> updateProfile(Map<String, dynamic> changes) async {
    if (changes.isEmpty) throw ArgumentError('At least one profile field is required');
    final body = await _request('PATCH', '/customers/me', payload: changes);
    return CustomerProfile.fromJson(_object(body['data']));
  }

  Future<List<CustomerAddress>> fetchAddresses() async {
    final body = await _request('GET', '/customers/me/addresses');
    final rows = body['data'];
    if (rows is! List) throw const FormatException('Address list is missing');
    return rows.whereType<Map<String, dynamic>>().map(CustomerAddress.fromJson).toList(growable: false);
  }

  Future<CustomerAddress> createAddress(Map<String, dynamic> address) async {
    final body = await _request('POST', '/customers/me/addresses', payload: address);
    return CustomerAddress.fromJson(_object(body['data']));
  }

  Future<CustomerAddress> updateAddress(String addressId, Map<String, dynamic> changes) async {
    if (changes.isEmpty) throw ArgumentError('At least one address field is required');
    final body = await _request('PATCH', '/customers/me/addresses/${Uri.encodeComponent(addressId)}', payload: changes);
    return CustomerAddress.fromJson(_object(body['data']));
  }

  Future<CustomerAddress> setDefaultAddress(String addressId) async {
    final body = await _request('POST', '/customers/me/addresses/${Uri.encodeComponent(addressId)}/default');
    return CustomerAddress.fromJson(_object(body['data']));
  }

  Future<void> deleteAddress(String addressId) async {
    await _request('DELETE', '/customers/me/addresses/${Uri.encodeComponent(addressId)}');
  }

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? payload,
  }) async {
    final uri = Uri.parse('$_baseUrl$path');
    final request = http.Request(method, uri)..headers.addAll(_headers);
    if (payload != null) request.body = jsonEncode(payload);
    final streamed = await _client.send(request).timeout(const Duration(seconds: 10));
    final response = await http.Response.fromStream(streamed);
    final decoded = response.body.isEmpty ? <String, dynamic>{} : jsonDecode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded is Map<String, dynamic> ? decoded['message'] : null;
      throw CustomerApiException(
        response.statusCode,
        message is String ? message : 'MealGo account request failed',
      );
    }
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Unexpected MealGo account response');
    }
    return decoded;
  }

  Map<String, dynamic> _object(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    throw const FormatException('Expected an account object');
  }

  void close() => _client.close();
}

class CustomerApiException implements Exception {
  const CustomerApiException(this.statusCode, this.message);
  final int statusCode;
  final String message;

  @override
  String toString() => 'CustomerApiException($statusCode): $message';
}
