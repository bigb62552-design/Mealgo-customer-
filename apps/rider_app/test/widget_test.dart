import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mealgo_rider/app.dart';

void main() {
  testWidgets('rider app opens dashboard and navigation', (tester) async {
    await tester.pumpWidget(const MealGoRiderApp());
    expect(find.text('Habari, Rider 👋'), findsOneWidget);
    final deliveriesDestination = find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Deliveries'),
    );
    expect(deliveriesDestination, findsOneWidget);
    await tester.tap(deliveriesDestination);
    await tester.pumpAndSettle();
    expect(find.text('Oda za majaribio tu — hazitoki kwa wateja halisi.'), findsOneWidget);
  });
}
