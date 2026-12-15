import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';
import '../models/meal_detail.dart';

class MealApiService {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  Future<Map<String, dynamic>> _getJson(String endpoint) async {
    final response = await http.get(Uri.parse('$_baseUrl/$endpoint'));

    if (response.statusCode != 200) {
      throw Exception('Грешка при вчитување податоци (${response.statusCode})');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<List<Category>> fetchCategories() async {
    final data = await _getJson('categories.php');
    final list = (data['categories'] as List<dynamic>?) ?? [];
    return list
        .map((item) => Category.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<Meal>> fetchMealsByCategory(String category) async {
    final encoded = Uri.encodeComponent(category);
    final data = await _getJson('filter.php?c=$encoded');
    final list = (data['meals'] as List<dynamic>?) ?? [];
    return list
        .map((item) => Meal.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<Meal>> searchMealsInCategory(
      String query,
      String category,
      ) async {
    final encoded = Uri.encodeComponent(query);
    final data = await _getJson('search.php?s=$encoded');
    final list = (data['meals'] as List<dynamic>?) ?? [];
    return list
        .map((item) => Meal.fromJson(item as Map<String, dynamic>))
        .where(
          (meal) =>
      (meal.category ?? '').toLowerCase() == category.toLowerCase(),
    )
        .toList();
  }

  Future<MealDetail> fetchMealDetail(String id) async {
    final encoded = Uri.encodeComponent(id);
    final data = await _getJson('lookup.php?i=$encoded');
    final list = (data['meals'] as List<dynamic>?) ?? [];
    if (list.isEmpty) {
      throw Exception('Рецептот не е пронајден.');
    }
    return MealDetail.fromJson(list.first as Map<String, dynamic>);
  }

  Future<MealDetail> fetchRandomMeal() async {
    final data = await _getJson('random.php');
    final list = (data['meals'] as List<dynamic>?) ?? [];
    if (list.isEmpty) {
      throw Exception('Не можеше да се вчита рандом рецепт.');
    }
    return MealDetail.fromJson(list.first as Map<String, dynamic>);
  }
}