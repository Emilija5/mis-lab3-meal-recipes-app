import 'package:flutter/foundation.dart';

import '../models/meal.dart';

class FavoritesService extends ChangeNotifier {
  FavoritesService._();
  static final FavoritesService instance = FavoritesService._();

  final List<Meal> _favorites = [];

  List<Meal> get favorites => List.unmodifiable(_favorites);

  bool isFavorite(String mealId) {
    return _favorites.any((meal) => meal.id == mealId);
  }

  void toggleFavorite(Meal meal) {
    final index = _favorites.indexWhere((m) => m.id == meal.id);
    if (index >= 0) {
      _favorites.removeAt(index);
    } else {
      _favorites.add(meal);
    }
    notifyListeners();
  }
}