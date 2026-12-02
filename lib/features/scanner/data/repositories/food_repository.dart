import '../models/food_product.dart';
import '../services/open_food_facts_service.dart';

class FoodRepository {
  FoodRepository({required OpenFoodFactsService service}) : _service = service;

  final OpenFoodFactsService _service;

  Future<FoodProduct?> getProductByBarcode(String barcode) async {
    final cleanedBarcode = barcode.trim();

    if (cleanedBarcode.isEmpty) {
      throw ArgumentError('Barcode cannot be empty');
    }

    return _service.getProductByBarcode(cleanedBarcode);
  }
}
