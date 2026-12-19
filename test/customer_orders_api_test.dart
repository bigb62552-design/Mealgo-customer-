import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mealgo_customer/services/customer_orders_api.dart';

void main() {
  test('fetchOrders requests customer-scoped pagination and maps summaries', () async {
    late http.Request captured;
    final client = MockClient((request) async {
      captured = request;
      return http.Response(jsonEncode({'data': {
        'items': [{
          'id': 'order-1',
          'orderNumber': 'MG-001',
          'status': 'preparing',
          'totalTzs': '18500',
          'createdAt': '2026-12-20T08:00:00.000Z',
          'merchantName': 'Mama Kitchen',
          'branchName': 'Town',
          'itemCount': 2,
        }],
        'page': 2, 'limit': 10, 'total': 11, 'totalPages': 2,
      }}), 200);
    });
    final api = CustomerOrdersApi(accessToken: 'access-token', client: client, baseUrl: 'https://api.example.test/api/v1');
    final page = await api.fetchOrders(page: 2, limit: 10);
    expect(captured.url.path, '/api/v1/customers/me/orders');
    expect(captured.url.queryParameters, {'page': '2', 'limit': '10'});
    expect(captured.headers['authorization'], 'Bearer access-token');
    expect(page.items.single.totalTzs, 18500);
    expect(page.totalPages, 2);
    api.close();
  });

  test('fetchOrder maps order snapshot, line items and status history', () async {
    final client = MockClient((_) async => http.Response(jsonEncode({'data': {
      'order': {
        'id': 'order-1', 'orderNumber': 'MG-001', 'status': 'delivered',
        'deliveryAddress': {'addressText': 'Morogoro'},
        'subtotalTzs': '15000', 'deliveryFeeTzs': '2000',
        'discountTzs': '0', 'taxTzs': '0', 'totalTzs': '17000',
        'createdAt': '2026-12-20T08:00:00.000Z',
        'merchantName': 'Mama Kitchen', 'branchName': 'Town',
      },
      'deliveryAddress': {'addressText': 'Morogoro'},
      'items': [{
        'id': 'item-1', 'mealId': 'meal-1', 'mealName': 'Pilau',
        'unitPriceTzs': '7500', 'quantity': 2, 'lineTotalTzs': '15000',
      }],
      'statusHistory': [{'oldStatus': 'picked_up', 'newStatus': 'delivered', 'createdAt': '2026-12-20T09:00:00.000Z'}],
    }}), 200));
    final api = CustomerOrdersApi(accessToken: 'token', client: client, baseUrl: 'https://api.example.test');
    final order = await api.fetchOrder('order-1');
    expect(order.summary.status, 'delivered');
    expect(order.totalTzs, 17000);
    expect(order.items.single.mealName, 'Pilau');
    expect(order.statusHistory.single.newStatus, 'delivered');
    api.close();
  });

  test('rejects invalid pagination before network access', () async {
    final client = MockClient((_) async => fail('No request should be sent'));
    final api = CustomerOrdersApi(accessToken: 'token', client: client, baseUrl: 'https://api.example.test');
    await expectLater(api.fetchOrders(limit: 51), throwsArgumentError);
    api.close();
  });
}
