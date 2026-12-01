import 'dart:convert';

import 'package:http/http.dart' as http;

class OpenFoodFactsService {
  OpenFoodFactsService({required http.Client client}) : _client = client;

  final http.Client _client;

  static const String _baseUrl = 'world.openfoodfacts.org';

  static final String _fields = [
    'product_name',
    'brands',
    'image_front_url',
    'ingredients_text',
    'nutriments',
  ].join(',');

  Future<Map<String, dynamic>> getProduct(String barcode) async {
    final normalizedBarcode = barcode.trim();

    if (normalizedBarcode.isEmpty) {
      throw ArgumentError('Barcode tidak boleh kosong.');
    }

    final uri = Uri.https(_baseUrl, '/api/v3/product/$normalizedBarcode', {
      'fields': _fields,
    });

    final response = await _client
        .get(
          uri,
          headers: {
            'Accept': 'application/json',
            'User-Agent': 'Healbite/1.0 (contact: healbite@gmail.com)',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('API error: ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Response API tidak valid.');
    }

    final status = decoded['status'];
    final product = decoded['product'];

    if (status != 1 || product is! Map<String, dynamic>) {
      throw ProductNotFoundException(normalizedBarcode);
    }

    return product;
  }
}

class ProductNotFoundException implements Exception {
  ProductNotFoundException(this.barcode);

  final String barcode;

  @override
  String toString() {
    return 'Produk dengan barcode $barcode tidak ditemukan.';
  }
}
