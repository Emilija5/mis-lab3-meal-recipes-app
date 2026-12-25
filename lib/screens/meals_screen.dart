import 'dart:async';
import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api_service.dart';
import '../widgets/meal_grid_item.dart';
import 'meal_detail_screen.dart';
import 'favorites_screen.dart';

class MealsScreen extends StatefulWidget {
  final String categoryName;

  const MealsScreen({
    super.key,
    required this.categoryName,
  });

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final MealApiService _apiService = MealApiService();
  final TextEditingController _searchController = TextEditingController();

  List<Meal> _allMeals = [];
  List<Meal> _displayedMeals = [];
  bool _isLoading = true;
  String? _errorMessage;
  Timer? _debounce;
  int _searchToken = 0;

  @override
  void initState() {
    super.initState();
    _loadMeals();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMeals() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final meals = await _apiService.fetchMealsByCategory(widget.categoryName);
      if (!mounted) return;
      setState(() {
        _allMeals = meals;
        _displayedMeals = meals;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Грешка при вчитување на јадењата.';
        _isLoading = false;
      });
    }
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    final trimmed = query.trim();

    if (trimmed.isEmpty) {
      _searchToken++;
      setState(() {
        _displayedMeals = _allMeals;
        _isLoading = false;
        _errorMessage = null;
      });
      return;
    }

    setState(() {});
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      final token = ++_searchToken;
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      try {
        final results = await _apiService.searchMealsInCategory(
          trimmed,
          widget.categoryName,
        );
        if (!mounted || token != _searchToken) return;
        setState(() {
          _displayedMeals = results;
          _isLoading = false;
        });
      } catch (e) {
        if (!mounted || token != _searchToken) return;
        setState(() {
          _errorMessage = 'Грешка при пребарување.';
          _isLoading = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.categoryName),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FavoritesScreen(),
                ),
              );
            },
            tooltip: 'Омилени рецепти',
            icon: const Icon(Icons.favorite),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Пребарај јадење во ${widget.categoryName}...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _onSearchChanged('');
                  },
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: _buildBody(),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_errorMessage!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadMeals,
              child: const Text('Обиди се повторно'),
            ),
          ],
        ),
      );
    }

    if (_displayedMeals.isEmpty) {
      return const Center(
        child: Text('Нема пронајдени јадења.'),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.82,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: _displayedMeals.length,
      itemBuilder: (context, index) {
        final meal = _displayedMeals[index];
        return MealGridItem(
          meal: meal,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MealDetailScreen(mealId: meal.id),
              ),
            );
          },
        );
      },
    );
  }
}