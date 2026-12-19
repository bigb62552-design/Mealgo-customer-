import 'package:flutter_test/flutter_test.dart';
import 'package:mealgo_customer/data/sample_data.dart';
import 'package:mealgo_customer/state/cart_store.dart';
import 'package:mealgo_customer/screens/feature_screens.dart';

void main() {
  test('customer screen catalogue contains 30 unique destinations', () {
    expect(mealGoCustomerScreens, hasLength(30));
    expect(mealGoCustomerScreens.map((screen) => screen.title).toSet(), hasLength(30));
  });

  group('CartStore', () {
    late CartStore cart;
    setUp(() => cart = CartStore());

    test('adds meals and calculates subtotal', () {
      cart.add(sampleMeals.first);
      cart.add(sampleMeals.first);
      expect(cart.quantity(sampleMeals.first), 2);
      expect(cart.itemCount, 2);
      expect(cart.total, sampleMeals.first.price * 2);
    });

    test('removes one item and removes the meal at zero', () {
      final meal = sampleMeals.first;
      cart.add(meal);
      cart.add(meal);
      cart.remove(meal);
      expect(cart.quantity(meal), 1);
      cart.remove(meal);
      expect(cart.quantity(meal), 0);
      expect(cart.meals, isEmpty);
      expect(cart.total, 0);
    });

    test('clear empties the cart', () {
      cart.add(sampleMeals.first);
      cart.add(sampleMeals[1]);
      cart.clear();
      expect(cart.itemCount, 0);
      expect(cart.meals, isEmpty);
      expect(cart.total, 0);
    });
  });
}
