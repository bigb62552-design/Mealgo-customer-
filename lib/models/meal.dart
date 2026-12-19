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
}
