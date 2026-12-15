class Meal {
  final String id;
  final String name;
  final String thumbnail;
  final String? category;

  const Meal({
    required this.id,
    required this.name,
    required this.thumbnail,
    this.category,
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    return Meal(
      id: (json['idMeal'] as String?) ?? '',
      name: (json['strMeal'] as String?) ?? '',
      thumbnail: (json['strMealThumb'] as String?) ?? '',
      category: json['strCategory'] as String?,
    );
  }
}