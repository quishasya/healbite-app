import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../data/repositories/food_repository.dart';
import '../data/services/open_food_facts_service.dart';
import 'scanner_state.dart';

final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();

  ref.onDispose(client.close);

  return client;
});

final openFoodFactsServiceProvider = Provider<OpenFoodFactsService>((ref) {
  final client = ref.watch(httpClientProvider);

  return OpenFoodFactsService(client: client);
});

final foodRepositoryProvider = Provider<FoodRepository>((ref) {
  final service = ref.watch(openFoodFactsServiceProvider);

  return FoodRepository(service: service);
});

final scannerProvider = NotifierProvider<ScannerNotifier, ScannerState>(
  ScannerNotifier.new,
);

class ScannerNotifier extends Notifier<ScannerState> {
  bool _isProcessing = false;

  @override
  ScannerState build() {
    return const ScannerState();
  }

  Future<void> scanBarcode(String barcode) async {
    if (_isProcessing) return;

    final cleanedBarcode = barcode.trim();

    if (cleanedBarcode.isEmpty) return;

    _isProcessing = true;

    state = const ScannerState(status: ScannerStatus.loading);

    try {
      final repository = ref.read(foodRepositoryProvider);

      final product = await repository.getProductByBarcode(cleanedBarcode);

      if (product == null) {
        state = const ScannerState(status: ScannerStatus.notFound);
        return;
      }

      state = ScannerState(status: ScannerStatus.success, product: product);
    } catch (e) {
      state = ScannerState(
        status: ScannerStatus.error,
        errorMessage: e.toString(),
      );
    } finally {
      _isProcessing = false;
    }
  }

  void reset() {
    state = const ScannerState();
  }
}
