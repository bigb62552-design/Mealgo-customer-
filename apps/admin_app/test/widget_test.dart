import 'package:flutter_test/flutter_test.dart';
import 'package:mealgo_admin/app.dart';

void main() {
  testWidgets('admin app shows protected OTP sign-in gate', (tester) async {
    await tester.pumpWidget(const MealGoAdminApp());
    await tester.pumpAndSettle();

    expect(find.text('MealGo Admin'), findsOneWidget);
    expect(find.text('Authorized administrators only'), findsOneWidget);
    expect(find.text('Admin phone (+255...)'), findsOneWidget);
    expect(find.text('Send OTP'), findsOneWidget);
  });
}
