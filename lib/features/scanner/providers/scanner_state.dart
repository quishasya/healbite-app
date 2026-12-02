import '../data/models/food_product.dart';

enum ScannerStatus { idle, loading, success, notFound, error }

class ScannerState {
  const ScannerState({
    this.status = ScannerStatus.idle,
    this.product,
    this.errorMessage,
  });

  final ScannerStatus status;
  final FoodProduct? product;
  final String? errorMessage;

  bool get isLoading => status == ScannerStatus.loading;

  bool get hasProduct => status == ScannerStatus.success;

  bool get hasError => status == ScannerStatus.error;

  ScannerState copyWith({
    ScannerStatus? status,
    FoodProduct? product,
    String? errorMessage,
  }) {
    return ScannerState(
      status: status ?? this.status,
      product: product ?? this.product,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
