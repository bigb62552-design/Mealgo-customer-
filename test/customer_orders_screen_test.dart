import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mealgo_customer/screens/customer_orders_screen.dart';
import 'package:mealgo_customer/services/customer_orders_api.dart';

void main() {
  testWidgets('customer can open an order and view its real detail response', (tester) async {
    final client = MockClient((request) async {
      if (request.url.path.endsWith('/orders')) {
        return http.Response(jsonEncode({'data': {
          'items': [{
            'id': 'order-1', 'orderNumber': 'MG-1001', 'status': 'delivered',
            'totalTzs': 17000, 'merchantName': 'Mama Kitchen',
            'branchName': 'Town', 'itemCount': 1,
          }],
          'page': 1, 'limit': 20, 'total': 1, 'totalPages': 1,
        }}), 200);
      }
      return http.Response(jsonEncode({'data': {
        'order': {
          'id': 'order-1', 'orderNumber': 'MG-1001', 'status': 'delivered',
          'deliveryAddress': {'addressText': 'Morogoro mjini'},
          'subtotalTzs': 15000, 'deliveryFeeTzs': 2000,
          'discountTzs': 0, 'taxTzs': 0, 'totalTzs': 17000,
          'merchantName': 'Mama Kitchen', 'branchName': 'Town',
        },
        'items': [{
          'id': 'item-1', 'mealName': 'Chicken Pilau',
          'unitPriceTzs': 15000, 'quantity': 1, 'lineTotalTzs': 15000,
        }],
        'statusHistory': [{'newStatus': 'delivered'}],
      }}), 200);
    });
    final api = CustomerOrdersApi(accessToken: 'token', client: client, baseUrl: 'https://api.example.test/api/v1');
    await tester.pumpWidget(MaterialApp(home: CustomerOrdersScreen(api: api)));
    await tester.pumpAndSettle();
    expect(find.text('MG-1001'), findsOneWidget);
    await tester.tap(find.text('MG-1001'));
    await tester.pumpAndSettle();
    expect(find.text('Chicken Pilau'), findsOneWidget);
    expect(find.text('Morogoro mjini'), findsOneWidget);
    expect(find.text('TSh 17000'), findsOneWidget);
    api.close();
  });
}
