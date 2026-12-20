import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mealgo_merchant/app.dart';
import 'package:mealgo_merchant/screens/merchant_auth_gate.dart';

void main() {
  testWidgets('merchant app mounts its protected authentication gate', (tester) async {
    await tester.pumpWidget(const MealGoMerchantApp());
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.title, 'MealGo Merchant');
    expect(find.byType(MerchantAuthGate), findsOneWidget);
  });
}
