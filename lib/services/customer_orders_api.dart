import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/customer_order.dart';

class CustomerOrdersApi {
  CustomerOrdersApi({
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


  Future<Map<String, dynamic>> createOrder({
    required String branchId,
    required List<Map<String, dynamic>> items,
    required Map<String, dynamic> deliveryAddress,
    String? customerNote,
  }) async {
    final uri = Uri.parse('$_baseUrl/customers/me/orders');
    final response = await _client.post(uri, headers: {
      'Accept': 'application/json', 'Content-Type': 'application/json',
      'Authorization': 'Bearer $accessToken',
    }, body: jsonEncode({
      'branchId': branchId, 'items': items, 'deliveryAddress': deliveryAddress,
      if (customerNote != null && customerNote.trim().isNotEmpty) 'customerNote': customerNote.trim(),
    })).timeout(const Duration(seconds: 15));
    final decoded = response.body.isEmpty ? <String, dynamic>{} : jsonDecode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded is Map<String, dynamic> ? decoded['message'] : null;
      throw CustomerOrdersApiException(response.statusCode, message is String ? message : 'Could not place order');
    }
    if (decoded is! Map<String, dynamic>) throw const FormatException('Unexpected create-order response');
    return decoded;
  }

  Future<CustomerOrderPage> fetchOrders({int page = 1, int limit = 20}) async {
    if (page < 1 || limit < 1 || limit > 50) {
      throw ArgumentError('Page must be positive and limit must be between 1 and 50');
    }
    final body = await _get('/customers/me/orders', {'page': '$page', 'limit': '$limit'});
    final data = body['data'];
    if (data is! Map<String, dynamic> || data['items'] is! List) {
      throw const FormatException('Unexpected order list response');
    }
    final items = (data['items'] as List)
        .whereType<Map<String, dynamic>>()
        .map(CustomerOrderSummary.fromJson)
        .toList(growable: false);
    return CustomerOrderPage(
      items: items,
      page: _number(data['page']),
      limit: _number(data['limit']),
      total: _number(data['total']),
      totalPages: _number(data['totalPages']),
    );
  }

  Future<CustomerOrderDetail> fetchOrder(String orderId) async {
    final body = await _get('/customers/me/orders/${Uri.encodeComponent(orderId)}');
    return CustomerOrderDetail.fromJson(body['data'] as Map<String, dynamic>);
  }


  Future<Map<String, dynamic>> fetchTracking(String orderId) async {
    final body = await _get('/customers/me/orders/${Uri.encodeComponent(orderId)}/tracking');
    final data = body['data'];
    if (data is! Map<String, dynamic>) throw const FormatException('Tracking data is missing');
    return data;
  }

  Future<Map<String, dynamic>> _get(String path, [Map<String, String>? query]) async {
    final uri = Uri.parse('$_baseUrl$path').replace(queryParameters: query);
    final response = await _client.get(uri, headers: {
      'Accept': 'application/json',
      'Authorization': 'Bearer $accessToken',
    }).timeout(const Duration(seconds: 10));
    final decoded = response.body.isEmpty ? <String, dynamic>{} : jsonDecode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded is Map<String, dynamic> ? decoded['message'] : null;
      throw CustomerOrdersApiException(response.statusCode, message is String ? message : 'Order request failed');
    }
    if (decoded is! Map<String, dynamic>) throw const FormatException('Unexpected order API response');
    return decoded;
  }

  int _number(dynamic value) => value is num ? value.toInt() : int.tryParse('$value') ?? 0;

  void close() => _client.close();
}

class CustomerOrderPage {
  const CustomerOrderPage({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });
  final List<CustomerOrderSummary> items;
  final int page;
  final int limit;
  final int total;
  final int totalPages;
}

class CustomerOrdersApiException implements Exception {
  const CustomerOrdersApiException(this.statusCode, this.message);
  final int statusCode;
  final String message;

  @override
  String toString() => 'CustomerOrdersApiException($statusCode): $message';
}
