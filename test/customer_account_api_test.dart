import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mealgo_customer/services/customer_account_api.dart';

void main() {
  test('fetchProfile sends bearer token and maps customer profile', () async {
    late http.Request captured;
    final client = MockClient((request) async {
      captured = request;
      return http.Response(jsonEncode({'data': {
        'id': 'customer-1',
        'fullName': 'Asha',
        'phoneE164': '+255700000001',
        'preferredLanguage': 'sw',
      }}), 200);
    });
    final api = CustomerAccountApi(accessToken: 'test-access-token', client: client, baseUrl: 'https://api.example.test/api/v1');
    final profile = await api.fetchProfile();
    expect(captured.method, 'GET');
    expect(captured.url.path, '/api/v1/customers/me');
    expect(captured.headers['authorization'], 'Bearer test-access-token');
    expect(profile.id, 'customer-1');
    expect(profile.fullName, 'Asha');
    api.close();
  });

  test('fetchAddresses parses numeric coordinates returned as strings', () async {
    final client = MockClient((_) async => http.Response(jsonEncode({'data': [{
      'id': 'address-1',
      'label': 'Home',
      'recipientName': 'Asha',
      'recipientPhone': '+255700000001',
      'addressText': 'Morogoro',
      'latitude': '-6.8',
      'longitude': '37.6',
      'isDefault': true,
    }]}), 200));
    final api = CustomerAccountApi(accessToken: 'token', client: client, baseUrl: 'https://api.example.test');
    final addresses = await api.fetchAddresses();
    expect(addresses, hasLength(1));
    expect(addresses.single.latitude, -6.8);
    expect(addresses.single.isDefault, isTrue);
    api.close();
  });

  test('surfaces API authorization errors without exposing fake login', () async {
    final client = MockClient((_) async => http.Response(jsonEncode({'message': 'Invalid or expired access token'}), 401));
    final api = CustomerAccountApi(accessToken: 'expired-token', client: client, baseUrl: 'https://api.example.test');
    await expectLater(
      api.fetchProfile(),
      throwsA(isA<CustomerApiException>().having((error) => error.statusCode, 'statusCode', 401)),
    );
    api.close();
  });

  test('rejects empty profile updates before making a request', () async {
    final client = MockClient((_) async => fail('No request should be sent'));
    final api = CustomerAccountApi(accessToken: 'token', client: client, baseUrl: 'https://api.example.test');
    await expectLater(api.updateProfile({}), throwsArgumentError);
    api.close();
  });
}
