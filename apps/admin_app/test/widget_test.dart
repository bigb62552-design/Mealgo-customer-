import 'package:flutter_test/flutter_test.dart';
import 'package:mealgo_admin/app.dart';

void main() {
  testWidgets('admin dashboard renders navigation', (tester) async {
    await tester.pumpWidget(const MealGoAdminApp());
    expect(find.text('Platform overview'), findsOneWidget);
    await tester.tap(find.text('Approvals'));
    await tester.pumpAndSettle();
    expect(find.text('Merchant & rider approvals'), findsOneWidget);
  });
}
