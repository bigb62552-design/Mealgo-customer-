import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mealgo_admin/app.dart';
import 'package:mealgo_admin/screens/admin_auth_gate.dart';

void main() {
  testWidgets('admin app mounts its protected authentication gate', (tester) async {
    await tester.pumpWidget(const MealGoAdminApp());
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.title, 'MealGo Admin');
    expect(find.byType(AdminAuthGate), findsOneWidget);
  });
}
