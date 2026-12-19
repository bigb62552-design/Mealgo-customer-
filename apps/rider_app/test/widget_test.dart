import 'package:flutter_test/flutter_test.dart';
import 'package:mealgo_rider/app.dart';

void main() {
  testWidgets('rider app opens dashboard and navigation', (tester) async {
    await tester.pumpWidget(const MealGoRiderApp());
    expect(find.text('Habari, Rider 👋'), findsOneWidget);
    await tester.tap(find.text('Deliveries'));
    await tester.pumpAndSettle();
    expect(find.text('Oda za majaribio tu — hazitoki kwa wateja halisi.'), findsOneWidget);
  });
}
