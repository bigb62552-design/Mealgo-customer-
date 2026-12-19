import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/catalog_api.dart';
import '../state/cart_store.dart';
import '../widgets/meal_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.cartStore});
  final CartStore cartStore;
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final CatalogApi _catalogApi = CatalogApi();
  String query = '';
  late Future<List<Meal>> _resultsFuture;

  @override
  void initState() {
    super.initState();
    _resultsFuture = _catalogApi.fetchMealsOrDemo();
  }

  void _search(String value) {
    setState(() {
      query = value;
      _resultsFuture = _catalogApi.fetchMealsOrDemo(query: value);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(18), children: [
      const Text('Discover food', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
      const SizedBox(height: 16),
      TextField(onChanged: _search, decoration: const InputDecoration(hintText: 'Search meals or restaurants', prefixIcon: Icon(Icons.search))),
      const SizedBox(height: 20),
      Text(query.isEmpty ? 'Popular meals' : 'Search results', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      FutureBuilder<List<Meal>>(
        future: _resultsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()));
          }
          final results = snapshot.data ?? const <Meal>[];
          if (_catalogApi.lastRequestUsedDemoData) {
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Showing sample results because the live catalogue is unavailable.', style: TextStyle(color: Colors.black54, fontSize: 12)),
              const SizedBox(height: 10),
              if (results.isEmpty) const Text('No sample meals found.'),
              ...results.map((meal) => MealCard(meal: meal, cartStore: widget.cartStore)),
            ]);
          }
          if (results.isEmpty) {
            return const Padding(padding: EdgeInsets.all(24), child: Text('No meals found. Try another search.'));
          }
          return Column(children: results.map((meal) => MealCard(meal: meal, cartStore: widget.cartStore)).toList());
        },
      ),
    ]);
  }
}