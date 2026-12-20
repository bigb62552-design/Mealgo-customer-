import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mealgo_rider/app.dart';
import 'package:mealgo_rider/screens/rider_auth_gate.dart';

void main() {
  testWidgets('rider app mounts its protected authentication gate', (tester) async {
    await tester.pumpWidget(const MealGoRiderApp());
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.title, 'MealGo Rider');
    expect(find.byType(RiderAuthGate), findsOneWidget);
  });
}
