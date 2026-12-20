import 'package:flutter/foundation.dart';
import '../models/meal.dart';

class CartStore extends ChangeNotifier {
  final Map<String, int> _items = {};
  final Map<String, Meal> _meals = {};

  int quantity(Meal meal) => _items[meal.id] ?? 0;
  int get itemCount => _items.values.fold(0, (sum, value) => sum + value);
  List<Meal> get meals => _items.keys.map((id) => _meals[id]!).toList();
  Set<String> get branchIds => _meals.values.map((meal) => meal.branchId).whereType<String>().toSet();
  bool get hasDemoMeals => _meals.values.any((meal) => meal.branchId == null);
  int get total => _items.entries.fold(0, (sum, entry) => sum + _meals[entry.key]!.price * entry.value);

  void add(Meal meal) {
    _meals[meal.id] = meal;
    _items.update(meal.id, (value) => value + 1, ifAbsent: () => 1);
    notifyListeners();
  }

  void remove(Meal meal) {
    final current = _items[meal.id] ?? 0;
    if (current <= 1) {
      _items.remove(meal.id);
      _meals.remove(meal.id);
    } else {
      _items[meal.id] = current - 1;
    }
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _meals.clear();
    notifyListeners();
  }
}
