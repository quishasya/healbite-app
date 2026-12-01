import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../data/food_product.dart';
import '../data/open_food_facts_service.dart';
import '../data/food_repository.dart';

final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();

  ref.onDispose(client.close);

  return client;
});

final openFoodFactsServiceProvider =
    Provider<OpenFoodFactsService>((ref) {
  final client = ref.watch(httpClientProvider);

  return OpenFoodFactsService(client: client);
});

final foodRepositoryProvider = Provider<FoodRepository>((ref) {
  final service = ref.watch(openFoodFactsServiceProvider);

  return FoodRepository(service: service);
});

final foodProductProvider =
    FutureProvider.autoDispose.family<FoodProduct, String>(
  (ref, barcode) async {
    final repository = ref.watch(foodRepositoryProvider);

    return repository.getProduct(barcode);
  },
);