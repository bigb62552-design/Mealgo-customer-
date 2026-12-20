import 'package:flutter/material.dart';
import '../state/cart_store.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, required this.cartStore, required this.accessToken});
  final CartStore cartStore;
  final String accessToken;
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
          if (cartStore.hasDemoMeals || cartStore.branchIds.length != 1) const Padding(padding: EdgeInsets.only(top: 8), child: Text('Checkout requires live meals from one restaurant branch. Remove sample or mixed-branch items.', style: TextStyle(color: Colors.redAccent))),
          const Divider(height: 30),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Subtotal', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)), Text('TSh ${cartStore.total}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900))]),
          const SizedBox(height: 18),
          FilledButton(onPressed: cartStore.hasDemoMeals || cartStore.branchIds.length != 1 ? null : () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => CheckoutScreen(cartStore: cartStore, accessToken: accessToken))), style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFF6B4A), padding: const EdgeInsets.all(16)), child: const Text('Continue to checkout')),
        ],
      ]);
    });
  }
}
