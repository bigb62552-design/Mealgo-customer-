import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/catalog_api.dart';
import '../state/cart_store.dart';
import '../widgets/meal_card.dart';

class MerchantDiscoveryScreen extends StatefulWidget {
  const MerchantDiscoveryScreen({super.key, required this.cartStore});
  final CartStore cartStore;

  @override
  State<MerchantDiscoveryScreen> createState() => _MerchantDiscoveryScreenState();
}

class _MerchantDiscoveryScreenState extends State<MerchantDiscoveryScreen> {
  final CatalogApi _api = CatalogApi();
  late Future<List<MealMerchant>> _merchants;

  @override
  void initState() {
    super.initState();
    _merchants = _api.fetchMerchantsOrDemo();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Restaurants')),
    body: FutureBuilder<List<MealMerchant>>(
      future: _merchants,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final merchants = snapshot.data ?? const <MealMerchant>[];
        if (merchants.isEmpty) {
          return const Center(child: Text('No restaurants are available yet.'));
        }
        return ListView(padding: const EdgeInsets.all(16), children: [
          if (_api.lastMerchantRequestUsedDemoData)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text('Sample restaurants are shown. Live merchant data is not connected yet.',
                style: TextStyle(color: Colors.black54, fontSize: 12)),
            ),
          ...merchants.map((merchant) => Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              leading: CircleAvatar(
                radius: 26,
                backgroundColor: const Color(0xFFFFE3DB),
                child: const Icon(Icons.storefront, color: Color(0xFFFF6B4A)),
              ),
              title: Text(merchant.name, style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text('${merchant.branchCount} branches • ${merchant.mealCount} meals'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => RestaurantMenuScreen(
                  merchant: merchant,
                  cartStore: widget.cartStore,
                ),
              )),
            ),
          )),
        ]);
      },
    ),
  );
}

class RestaurantMenuScreen extends StatefulWidget {
  const RestaurantMenuScreen({super.key, required this.merchant, required this.cartStore});
  final MealMerchant merchant;
  final CartStore cartStore;

  @override
  State<RestaurantMenuScreen> createState() => _RestaurantMenuScreenState();
}

class _RestaurantMenuScreenState extends State<RestaurantMenuScreen> {
  final CatalogApi _api = CatalogApi();
  late Future<List<Meal>> _meals;

  @override
  void initState() {
    super.initState();
    _meals = _api.fetchMealsOrDemo(query: widget.merchant.name);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.merchant.name)),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF24201F),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.restaurant, color: Colors.white, size: 34),
          const SizedBox(height: 12),
          Text(widget.merchant.name, style: const TextStyle(
            color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text('${widget.merchant.mealCount} listed meals',
            style: const TextStyle(color: Colors.white70)),
        ]),
      ),
      const SizedBox(height: 20),
      const Text('Menu', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
      const SizedBox(height: 10),
      FutureBuilder<List<Meal>>(
        future: _meals,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Padding(padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()));
          }
          final meals = snapshot.data ?? const <Meal>[];
          if (meals.isEmpty) return const Text('No meals found for this restaurant yet.');
          return Column(children: meals.map((meal) =>
            MealCard(meal: meal, cartStore: widget.cartStore)).toList());
        },
      ),
      if (_api.lastRequestUsedDemoData)
        const Text('Demo menu — connect the live catalogue to load restaurant meals.',
          style: TextStyle(color: Colors.black54, fontSize: 12)),
    ]),
  );
}
