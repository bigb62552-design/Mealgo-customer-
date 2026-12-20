import 'package:flutter_test/flutter_test.dart';
import 'package:mealgo_merchant/app.dart';

void main() {
  testWidgets('merchant app shows OTP sign-in gate before workspace', (tester) async {
    await tester.pumpWidget(const MealGoMerchantApp());
    await tester.pumpAndSettle();

    expect(find.text('MealGo Merchant'), findsOneWidget);
    expect(find.text('Ingia kwa namba ya simu ya akaunti ya mfanyabiashara.'), findsOneWidget);
    expect(find.text('Phone number (+255...)'), findsOneWidget);
    expect(find.text('Tuma OTP'), findsOneWidget);
  });
}
