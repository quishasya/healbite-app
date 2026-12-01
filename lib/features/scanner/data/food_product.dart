class FoodProduct {
  const FoodProduct({
    required this.barcode,
    required this.name,
    this.brands,
    this.imageUrl,
    this.ingredients,
    this.calories,
    this.protein,
    this.carbohydrates,
    this.fat,
  });

  final String barcode;
  final String name;
  final String? brands;
  final String? imageUrl;
  final String? ingredients;

  final double? calories;
  final double? protein;
  final double? carbohydrates;
  final double? fat;

  factory FoodProduct.fromJson(
    String barcode,
    Map<String, dynamic> json,
  ) {
    final nutriments = json['nutriments'];

    final nutrition = nutriments is Map<String, dynamic>
        ? nutriments
        : <String, dynamic>{};

    return FoodProduct(
      barcode: barcode,
      name: _stringValue(json['product_name']) ?? 'Produk tidak diketahui',
      brands: _stringValue(json['brands']),
      imageUrl: _stringValue(json['image_front_url']),
      ingredients: _stringValue(json['ingredients_text']),
      calories: _numberValue(nutrition['energy-kcal_100g']),
      protein: _numberValue(nutrition['proteins_100g']),
      carbohydrates: _numberValue(nutrition['carbohydrates_100g']),
      fat: _numberValue(nutrition['fat_100g']),
    );
  }

  static String? _stringValue(dynamic value) {
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }

    return null;
  }

  static double? _numberValue(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    if (value is String) {
      return double.tryParse(value);
    }

    return null;
  }
}