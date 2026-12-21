import 'dart:async';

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
  static const _debounceDuration = Duration(milliseconds: 400);

  final CatalogApi _catalogApi = CatalogApi();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  String query = '';
  late Future<List<Meal>> _resultsFuture;

  @override
  void initState() {
    super.initState();
    _resultsFuture = _catalogApi.fetchMealsOrDemo();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    setState(() => query = value.trim());

    _debounce = Timer(_debounceDuration, () {
      if (!mounted) return;
      setState(() {
        _resultsFuture = _catalogApi.fetchMealsOrDemo(query: query);
      });
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() {
      query = '';
      _resultsFuture = _catalogApi.fetchMealsOrDemo();
    });
  }

  void _retry() {
    setState(() {
      _resultsFuture = _catalogApi.fetchMealsOrDemo(query: query);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'Discover food',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _searchController,
          onChanged: _onSearchChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Search meals or restaurants',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: _clearSearch,
                    icon: const Icon(Icons.close),
                  ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          query.isEmpty ? 'Popular meals' : 'Search results',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        FutureBuilder<List<Meal>>(
          future: _resultsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (snapshot.hasError) {
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Text('Could not load meals. Check your connection and try again.'),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _retry,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try again'),
                    ),
                  ],
                ),
              );
            }

            final results = snapshot.data ?? const <Meal>[];
            if (_catalogApi.lastRequestUsedDemoData) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Showing sample results because the live catalogue is unavailable.',
                    style: TextStyle(color: Colors.black54, fontSize: 12),
                  ),
                  const SizedBox(height: 10),
                  if (results.isEmpty) const Text('No sample meals found.'),
                  ...results.map(
                    (meal) => MealCard(meal: meal, cartStore: widget.cartStore),
                  ),
                ],
              );
            }

            if (results.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Text('No meals found. Try another search.'),
              );
            }

            return Column(
              children: results
                  .map((meal) => MealCard(meal: meal, cartStore: widget.cartStore))
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}
