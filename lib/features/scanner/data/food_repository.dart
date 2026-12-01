import 'food_product.dart';
import 'open_food_facts_service.dart';

class FoodRepository {
  FoodRepository({
    required OpenFoodFactsService service,
  }) : _service = service;

  final OpenFoodFactsService _service;

  Future<FoodProduct> getProduct(String barcode) async {
    final json = await _service.getProduct(barcode);

    return FoodProduct.fromJson(barcode, json);
  }
}