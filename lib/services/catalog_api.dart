import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../data/sample_data.dart';
import '../models/meal.dart';

class MealCategory {
  const MealCategory({required this.id, required this.name});
  final String id;
  final String name;

  factory MealCategory.fromJson(Map<String, dynamic> json) => MealCategory(
        id: '${json['id'] ?? ''}',
        name: '${json['name'] ?? 'Category'}',
      );
}

class MealMerchant {
  const MealMerchant({
    required this.id,
    required this.name,
    required this.branchCount,
    required this.mealCount,
  });
  final String id;
  final String name;
  final int branchCount;
  final int mealCount;

  factory MealMerchant.fromJson(Map<String, dynamic> json) => MealMerchant(
        id: '${json['id'] ?? ''}',
        name: '${json['display_name'] ?? 'MealGo restaurant'}',
        branchCount: int.tryParse('${json['branch_count'] ?? 0}') ?? 0,
        mealCount: int.tryParse('${json['meal_count'] ?? 0}') ?? 0,
      );
}

class CatalogApi {
  CatalogApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  bool lastRequestUsedDemoData = false;
  bool lastCategoryRequestUsedDemoData = false;\n  bool lastMerchantRequestUsedDemoData = false;

  static const _baseUrl = String.fromEnvironment(
    'MEALGO_API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000/api/v1',
  );

  Future<List<Meal>> fetchMeals({String query = '', int limit = 50}) async {
    final uri = Uri.parse('$_baseUrl/meals').replace(queryParameters: {
      'page': '1',
      'limit': '$limit',
      if (query.trim().isNotEmpty) 'query': query.trim(),
    });
    final response = await _client.get(uri).timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) {
      throw Exception('Catalogue request failed (${response.statusCode})');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic> || decoded['data'] is! Map<String, dynamic>) {
      throw const FormatException('Unexpected catalogue response');
    }
    final data = decoded['data'] as Map<String, dynamic>;
    final rawItems = data['items'];
    if (rawItems is! List) throw const FormatException('Catalogue items are missing');
    return rawItems.whereType<Map<String, dynamic>>().map(Meal.fromJson).toList(growable: false);
  }

  Future<List<MealMerchant>> fetchMerchants({int limit = 30}) async {
    final uri = Uri.parse('$_baseUrl/merchants').replace(queryParameters: {'limit': '$limit'});
    final response = await _client.get(uri).timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) throw Exception('Merchants request failed (${response.statusCode})');
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic> || decoded['data'] is! List) {
      throw const FormatException('Unexpected merchants response');
    }
    return (decoded['data'] as List)
        .whereType<Map<String, dynamic>>()
        .map(MealMerchant.fromJson)
        .toList(growable: false);
  }

  Future<List<MealMerchant>> fetchMerchantsOrDemo() async {
    try {
      final merchants = await fetchMerchants();
      lastMerchantRequestUsedDemoData = false;
      return merchants;
    } catch (_) {
      lastMerchantRequestUsedDemoData = true;
      final names = sampleMeals.map((meal) => meal.restaurant).toSet().toList();
      return names.map((name) => MealMerchant(
        id: 'demo-$name',
        name: name,
        branchCount: 1,
        mealCount: sampleMeals.where((meal) => meal.restaurant == name).length,
      )).toList(growable: false);
    }
  }

  Future<List<MealCategory>> fetchCategories() async {
    final response = await _client.get(Uri.parse('$_baseUrl/categories')).timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) throw Exception('Categories request failed (${response.statusCode})');
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic> || decoded['data'] is! List) {
      throw const FormatException('Unexpected categories response');
    }
    return (decoded['data'] as List)
        .whereType<Map<String, dynamic>>()
        .map(MealCategory.fromJson)
        .toList(growable: false);
  }

  Future<List<MealCategory>> fetchCategoriesOrDemo() async {
    try {
      final categories = await fetchCategories();
      lastCategoryRequestUsedDemoData = false;
      return categories;
    } catch (_) {
      lastCategoryRequestUsedDemoData = true;
      return const [
        MealCategory(id: 'demo-burgers', name: 'Burgers'),
        MealCategory(id: 'demo-pizza', name: 'Pizza'),
        MealCategory(id: 'demo-chicken', name: 'Chicken'),
        MealCategory(id: 'demo-drinks', name: 'Drinks'),
        MealCategory(id: 'demo-local', name: 'Local'),
      ];
    }
  }

  Future<List<Meal>> fetchMealsOrDemo({String query = ''}) async {
    try {
      final meals = await fetchMeals(query: query);
      lastRequestUsedDemoData = false;
      return meals;
    } catch (_) {
      lastRequestUsedDemoData = true;
      final normalized = query.toLowerCase();
      return sampleMeals
          .where((meal) => '${meal.name} ${meal.restaurant}'.toLowerCase().contains(normalized))
          .toList(growable: false);
    }
  }

  void close() => _client.close();
}
