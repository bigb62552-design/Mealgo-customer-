import 'package:flutter_test/flutter_test.dart';
import 'package:mealgo_merchant/app.dart';
void main(){testWidgets('merchant app shows main navigation',(tester)async{
  await tester.pumpWidget(const MealGoMerchantApp());
  expect(find.text('MealGo Merchant'),findsOneWidget);
  expect(find.text('Orders'),findsOneWidget);
  expect(find.text('Menu'),findsOneWidget);
  expect(find.text('Settings'),findsOneWidget);
});}
