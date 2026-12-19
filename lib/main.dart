import 'package:flutter/material.dart';
import 'app.dart';
import 'state/cart_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MealGoApp(cartStore: CartStore()));
}
