import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../state/cart_store.dart';

class MealCard extends StatelessWidget {
  const MealCard({super.key, required this.meal, required this.cartStore});
  final Meal meal;
  final CartStore cartStore;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Row(children: [
        Container(width: 76, height: 76, alignment: Alignment.center, decoration: BoxDecoration(color: const Color(0xFFFFE9A3), borderRadius: BorderRadius.circular(16)), child: Text(meal.emoji, style: const TextStyle(fontSize: 38))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(meal.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          Text(meal.restaurant, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          const SizedBox(height: 5),
          Text('TSh ${meal.price}', style: const TextStyle(fontWeight: FontWeight.bold)),
          Text('★ ${meal.rating}', style: const TextStyle(fontSize: 12)),
        ])),
        IconButton.filled(onPressed: () => cartStore.add(meal), icon: const Icon(Icons.add), style: IconButton.styleFrom(backgroundColor: const Color(0xFFFFC928), foregroundColor: Colors.black)),
      ]),
    );
  }
}
