import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../data/sample_data.dart';
import '../models/meal.dart';

class CatalogApi {
  CatalogApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  bool lastRequestUsedDemoData = false;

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
    if (rawItems is! List) {
      throw const FormatException('Catalogue items are missing');
    }
    return rawItems
        .whereType<Map<String, dynamic>>()
        .map(Meal.fromJson)
        .toList(growable: false);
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