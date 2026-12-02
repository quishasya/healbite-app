import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/food_product.dart';

class OpenFoodFactsService {
  OpenFoodFactsService({required http.Client client}) : _client = client;

  final http.Client _client;

  Future<FoodProduct?> getProductByBarcode(String barcode) async {
    final uri = Uri.https(
      'world.openfoodfacts.org',
      '/api/v2/product/$barcode',
      {
        'fields':
            'product_name,brands,image_front_url,ingredients_text,nutriments',
      },
    );

    final response = await _client.get(uri, headers: {'User-Agent': 'HealbiteApp/1.0'});

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch product: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    if (data['status'] != 1 || data['product'] == null) {
      return null;
    }

    final productJson = data['product'] as Map<String, dynamic>;
    return FoodProduct.fromOpenFoodFacts(barcode, productJson);
  }
}
