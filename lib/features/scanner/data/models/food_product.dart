class FoodProduct {
  const FoodProduct({
    required this.barcode,
    required this.name,
    this.brand,
    this.imageUrl,
    this.ingredients,
    this.energyKcal,
    this.protein,
    this.carbohydrates,
    this.fat,
  });

  final String barcode;
  final String name;
  final String? brand;
  final String? imageUrl;
  final String? ingredients;

  final double? energyKcal;
  final double? protein;
  final double? carbohydrates;
  final double? fat;

  factory FoodProduct.fromOpenFoodFacts(
    String barcode,
    Map<String, dynamic> json,
  ) {
    final nutriments = json['nutriments'] as Map<String, dynamic>? ?? {};

    return FoodProduct(
      barcode: barcode,
      name: _readText(json['product_name']) ?? 'Unknown product',
      brand: _readText(json['brands']),
      imageUrl: _readText(json['image_front_url']),
      ingredients: _readText(json['ingredients_text']),
      energyKcal: _readNumber(
        nutriments['energy-kcal_100g'] ?? nutriments['energy-kcal_value'],
      ),
      protein: _readNumber(nutriments['proteins_100g']),
      carbohydrates: _readNumber(nutriments['carbohydrates_100g']),
      fat: _readNumber(nutriments['fat_100g']),
    );
  }

  static String? _readText(dynamic value) {
    if (value == null) return null;

    final text = value.toString().trim();
    if (text.isEmpty) return null;

    return text;
  }

  static double? _readNumber(dynamic value) {
    if (value == null) return null;

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value.toString());
  }
}
