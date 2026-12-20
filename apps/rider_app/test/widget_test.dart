import 'package:flutter_test/flutter_test.dart';
import 'package:mealgo_rider/app.dart';

void main() {
  testWidgets('rider app shows OTP sign-in gate before dashboard', (tester) async {
    await tester.pumpWidget(const MealGoRiderApp());
    await tester.pumpAndSettle();

    expect(find.text('MealGo Rider'), findsOneWidget);
    expect(find.text('Ingia kwa namba ya simu ya akaunti ya rider.'), findsOneWidget);
    expect(find.text('Phone number (+255...)'), findsOneWidget);
    expect(find.text('Tuma OTP'), findsOneWidget);
  });
}
