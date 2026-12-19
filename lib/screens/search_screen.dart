import 'package:flutter/material.dart';
import '../data/sample_data.dart';
import '../state/cart_store.dart';
import '../widgets/meal_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.cartStore});
  final CartStore cartStore;
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final results = sampleMeals.where((meal) => '${meal.name} ${meal.restaurant}'.toLowerCase().contains(query.toLowerCase())).toList();
    return ListView(padding: const EdgeInsets.all(18), children: [
      const Text('Discover food', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
      const SizedBox(height: 16),
      TextField(onChanged: (value) => setState(() => query = value), decoration: const InputDecoration(hintText: 'Search meals or restaurants', prefixIcon: Icon(Icons.search))),
      const SizedBox(height: 20),
      Text(query.isEmpty ? 'Popular meals' : '${results.length} result(s)', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      if (results.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Text('No meals found. Try another search.')),
      ...results.map((meal) => MealCard(meal: meal, cartStore: widget.cartStore)),
    ]);
  }
}
