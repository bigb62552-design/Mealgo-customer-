import 'package:flutter_test/flutter_test.dart';
import 'package:mealgo_customer/models/meal.dart';

void main() {
  test('Meal.fromJson maps API catalogue response fields', () {
    final meal = Meal.fromJson({
      'id': 'meal-123',
      'name': 'Chicken Pilau',
      'description': 'Spiced rice and chicken',
      'price_tzs': '8500',
      'merchant_name': 'Mama Kitchen',
      'branch_name': 'Town Centre',
    });

    expect(meal.id, 'meal-123');
    expect(meal.name, 'Chicken Pilau');
    expect(meal.restaurant, 'Mama Kitchen');
    expect(meal.description, 'Spiced rice and chicken');
    expect(meal.price, 8500);
  });
}