class Meal {
  const Meal({
    required this.id,
    required this.name,
    required this.restaurant,
    required this.description,
    required this.price,
    this.rating = 4.7,
    this.emoji = '🍽️',
  });

  final String id;
  final String name;
  final String restaurant;
  final String description;
  final int price;
  final double rating;
  final String emoji;

  factory Meal.fromJson(Map<String, dynamic> json) {
    final rawPrice = json['price_tzs'];
    final price = rawPrice is num ? rawPrice.toInt() : int.tryParse('$rawPrice') ?? 0;
    return Meal(
      id: '${json['id'] ?? ''}',
      name: '${json['name'] ?? 'Meal'}',
      restaurant: '${json['merchant_name'] ?? json['branch_name'] ?? 'MealGo merchant'}',
      description: '${json['description'] ?? ''}',
      price: price,
    );
  }
}