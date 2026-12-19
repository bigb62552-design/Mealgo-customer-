import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/catalog_api.dart';
import '../state/cart_store.dart';
import '../widgets/meal_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.cartStore, required this.onSearch});
  final CartStore cartStore;
  final VoidCallback onSearch;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final CatalogApi _catalogApi = CatalogApi();
  late Future<List<Meal>> _mealsFuture;

  @override
  void initState() {
    super.initState();
    _mealsFuture = _catalogApi.fetchMealsOrDemo();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.fromLTRB(18, 12, 18, 24), children: [
      Row(children: [
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('MealGo', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
          SizedBox(height: 3),
          Text('Delivering happiness to your door', style: TextStyle(color: Colors.black54, fontSize: 12)),
        ])),
        IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none_rounded, size: 27)),
      ]),
      const SizedBox(height: 18),
      const Text('Deliver to', style: TextStyle(color: Colors.black54, fontSize: 12)),
      const Row(children: [Icon(Icons.location_on, size: 18), SizedBox(width: 4), Text('Choose your location', style: TextStyle(fontWeight: FontWeight.bold)), Icon(Icons.keyboard_arrow_down)]),
      const SizedBox(height: 20),
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: const Color(0xFFFF6B4A), borderRadius: BorderRadius.circular(24)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('FLAVOR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, letterSpacing: 1.4)),
        Text('CRAFTED WITH LOVE', style: TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.w900)),
        SizedBox(height: 7),
        Text('Discover delicious meals from restaurants around you.', style: TextStyle(color: Colors.white70)),
      ])),
      const SizedBox(height: 18),
      InkWell(onTap: widget.onSearch, borderRadius: BorderRadius.circular(16), child: const IgnorePointer(child: TextField(decoration: InputDecoration(hintText: 'Search meals or restaurants', prefixIcon: Icon(Icons.search))))),
      const SizedBox(height: 24),
      const Text('Popular categories', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
      const SizedBox(height: 12),
      SizedBox(height: 82, child: ListView(scrollDirection: Axis.horizontal, children: const [
        _Category(emoji: '🍔', name: 'Burgers'), _Category(emoji: '🍕', name: 'Pizza'), _Category(emoji: '🍗', name: 'Chicken'), _Category(emoji: '🥤', name: 'Drinks'), _Category(emoji: '🍛', name: 'Local'),
      ])),
      const SizedBox(height: 18),
      const Text('Trending near you', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
      const SizedBox(height: 12),
      FutureBuilder<List<Meal>>(
        future: _mealsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()));
          }
          final meals = snapshot.data ?? const <Meal>[];
          if (_catalogApi.lastRequestUsedDemoData) {
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Showing sample meals. Live catalogue is not connected yet.', style: TextStyle(color: Colors.black54, fontSize: 12)),
              const SizedBox(height: 10),
              if (meals.isEmpty) const Text('No sample meals available.'),
              ...meals.take(4).map((meal) => MealCard(meal: meal, cartStore: widget.cartStore)),
            ]);
          }
          if (meals.isEmpty) {
            return const Padding(padding: EdgeInsets.all(16), child: Text('No meals are available yet. Please check again later.'));
          }
          return Column(children: meals.take(4).map((meal) => MealCard(meal: meal, cartStore: widget.cartStore)).toList());
        },
      ),
    ]);
  }
}

class _Category extends StatelessWidget {
  const _Category({required this.emoji, required this.name});
  final String emoji;
  final String name;
  @override
  Widget build(BuildContext context) => Container(width: 76, margin: const EdgeInsets.only(right: 10), padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text(emoji, style: const TextStyle(fontSize: 26)), Text(name, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600))]));
}