import 'package:flutter/material.dart';
import '../models/meal.dart';
import 'merchant_discovery_screen.dart';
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
  late Future<List<MealCategory>> _categoriesFuture;
  late Future<List<MealMerchant>> _merchantsFuture;

  @override
  void initState() {
    super.initState();
    _mealsFuture = _catalogApi.fetchMealsOrDemo();
    _categoriesFuture = _catalogApi.fetchCategoriesOrDemo();
    _merchantsFuture = _catalogApi.fetchMerchantsOrDemo();
  }

  String _emojiFor(String name) {
    final value = name.toLowerCase();
    if (value.contains('burger')) return '🍔';
    if (value.contains('pizza')) return '🍕';
    if (value.contains('chicken')) return '🍗';
    if (value.contains('drink') || value.contains('juice')) return '🥤';
    if (value.contains('local') || value.contains('swahili')) return '🍛';
    return '🍽️';
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
    children: [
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
      FutureBuilder<List<MealCategory>>(
        future: _categoriesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const SizedBox(height: 82, child: Center(child: CircularProgressIndicator()));
          final categories = snapshot.data ?? const <MealCategory>[];
          if (categories.isEmpty) return const Text('Categories will appear when merchants publish them.');
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(height: 82, child: ListView(scrollDirection: Axis.horizontal, children: categories.map((category) => _Category(emoji: _emojiFor(category.name), name: category.name)).toList())),
            if (_catalogApi.lastCategoryRequestUsedDemoData) const Text('Demo categories — live categories are not connected yet.', style: TextStyle(color: Colors.black54, fontSize: 11)),
          ]);
        },
      ),
      const SizedBox(height: 20),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Text('Restaurants near you', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
        TextButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => MerchantDiscoveryScreen(cartStore: widget.cartStore),
          )),
          child: const Text('See all'),
        ),
      ]),
      FutureBuilder<List<MealMerchant>>(
        future: _merchantsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SizedBox(height: 70, child: Center(child: CircularProgressIndicator()));
          }
          final merchants = snapshot.data ?? const <MealMerchant>[];
          if (merchants.isEmpty) return const Text('Restaurants will appear when merchants become available.');
          return SizedBox(height: 105, child: ListView(
            scrollDirection: Axis.horizontal,
            children: merchants.take(6).map((merchant) => SizedBox(
              width: 190,
              child: Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => RestaurantMenuScreen(merchant: merchant, cartStore: widget.cartStore),
                  )),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                      const Icon(Icons.storefront, color: Color(0xFFFF6B4A)),
                      const SizedBox(height: 5),
                      Text(merchant.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text('${merchant.mealCount} meals', style: const TextStyle(color: Colors.black54, fontSize: 11)),
                    ]),
                  ),
                ),
              ),
            )).toList(),
          ));
        },
      ),
      const SizedBox(height: 18),
      const Text('Trending near you', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
      const SizedBox(height: 12),
      FutureBuilder<List<Meal>>(
        future: _mealsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()));
          final meals = snapshot.data ?? const <Meal>[];
          if (_catalogApi.lastRequestUsedDemoData) return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Showing sample meals. Live catalogue is not connected yet.', style: TextStyle(color: Colors.black54, fontSize: 12)),
            const SizedBox(height: 10),
            if (meals.isEmpty) const Text('No sample meals available.'),
            ...meals.take(4).map((meal) => MealCard(meal: meal, cartStore: widget.cartStore)),
          ]);
          if (meals.isEmpty) return const Padding(padding: EdgeInsets.all(16), child: Text('No meals are available yet. Please check again later.'));
          return Column(children: meals.take(4).map((meal) => MealCard(meal: meal, cartStore: widget.cartStore)).toList());
        },
      ),
    ],
  );
}

class _Category extends StatelessWidget {
  const _Category({required this.emoji, required this.name});
  final String emoji;
  final String name;
  @override
  Widget build(BuildContext context) => Container(
    width: 76, margin: const EdgeInsets.only(right: 10), padding: const EdgeInsets.all(9),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Text(emoji, style: const TextStyle(fontSize: 26)),
      Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
    ]),
  );
}
