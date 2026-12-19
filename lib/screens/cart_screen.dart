import 'package:flutter/material.dart';
import '../state/cart_store.dart';
import 'feature_screens.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, required this.cartStore});
  final CartStore cartStore;
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(animation: cartStore, builder: (context, _) {
      return ListView(padding: const EdgeInsets.all(18), children: [
        const Text('Your cart', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
        const SizedBox(height: 18),
        if (cartStore.meals.isEmpty) const Padding(padding: EdgeInsets.only(top: 90), child: Column(children: [Icon(Icons.shopping_bag_outlined, size: 64, color: Colors.black38), SizedBox(height: 12), Text('Your cart is empty', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), Text('Add a meal and it will appear here.')]))
        else ...[
          ...cartStore.meals.map((meal) => Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)), child: Row(children: [
            Text(meal.emoji, style: const TextStyle(fontSize: 30)), const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(meal.name, style: const TextStyle(fontWeight: FontWeight.bold)), Text('TSh ${meal.price}') ])),
            IconButton(onPressed: () => cartStore.remove(meal), icon: const Icon(Icons.remove_circle_outline)),
            Text('${cartStore.quantity(meal)}', style: const TextStyle(fontWeight: FontWeight.bold)),
            IconButton(onPressed: () => cartStore.add(meal), icon: const Icon(Icons.add_circle_outline)),
          ]))),
          const Divider(height: 30),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Subtotal', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)), Text('TSh ${cartStore.total}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900))]),
          const SizedBox(height: 18),
          FilledButton(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => MealGoFeatureScreen(info: mealGoCustomerScreens[6], cartStore: cartStore))), style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFF6B4A), padding: const EdgeInsets.all(16)), child: const Text('Continue to checkout')),
        ],
      ]);
    });
  }
}
