import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../data/food_product.dart';
import '../providers/food_providers.dart';

class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() =>
      _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  final MobileScannerController _controller =
      MobileScannerController();

  bool _isProcessing = false;
  FoodProduct? _product;
  String? _errorMessage;

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isProcessing || _product != null) return;

    String? barcode;

    for (final item in capture.barcodes) {
      final value = item.rawValue;

      if (value != null && value.trim().isNotEmpty) {
        barcode = value.trim();
        break;
      }
    }

    if (barcode == null) return;

    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      await _controller.stop();

      final product = await ref.read(
        foodProductProvider(barcode).future,
      );

      if (!mounted) return;

      setState(() {
        _product = product;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage =
            'Produk belum ditemukan. Coba scan barcode lain.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  Future<void> _scanAgain() async {
    setState(() {
      _product = null;
      _errorMessage = null;
      _isProcessing = false;
    });

    await _controller.start();
  }

  @override
  void dispose() {
    unawaited(_controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F9FC),
        title: const Text(
          'Healbite',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: _product != null
            ? _buildProductResult(_product!)
            : _buildScanner(),
      ),
    );
  }

  Widget _buildScanner() {
    return Column(
      children: [
        const SizedBox(height: 12),
        const Text(
          'Scan your food',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Arahkan kamera ke barcode produk makanan',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 24),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  MobileScanner(
                    controller: _controller,
                    onDetect: _onDetect,
                  ),
                  const _ScannerFrame(),
                  if (_isProcessing)
                    Container(
                      color: Colors.black54,
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (_errorMessage != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.red,
              ),
            ),
          ),
        const Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Pastikan barcode terlihat jelas dan berada '
            'di dalam area scan.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black54,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProductResult(FoodProduct product) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Product found!',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                if (product.imageUrl != null)
                  Image.network(
                    product.imageUrl!,
                    height: 160,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) {
                      return const Icon(
                        Icons.fastfood,
                        size: 100,
                        color: Colors.grey,
                      );
                    },
                  )
                else
                  const Icon(
                    Icons.fastfood,
                    size: 100,
                    color: Colors.grey,
                  ),
                const SizedBox(height: 16),
                Text(
                  product.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (product.brands != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    product.brands!,
                    style: const TextStyle(
                      color: Colors.black54,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                _NutritionRow(
                  label: 'Calories',
                  value: product.calories,
                  unit: 'kcal',
                ),
                _NutritionRow(
                  label: 'Protein',
                  value: product.protein,
                  unit: 'g',
                ),
                _NutritionRow(
                  label: 'Carbohydrates',
                  value: product.carbohydrates,
                  unit: 'g',
                ),
                _NutritionRow(
                  label: 'Fat',
                  value: product.fat,
                  unit: 'g',
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (product.ingredients != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ingredients',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(product.ingredients!),
                ],
              ),
            ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _scanAgain,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                ),
                backgroundColor: const Color(0xFF2D6A4F),
                foregroundColor: Colors.white,
              ),
              child: const Text('Scan another product'),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Nutrition information is based on data '
            'provided by Open Food Facts.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _ScannerFrame extends StatelessWidget {
  const _ScannerFrame();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 260,
        height: 180,
        decoration: BoxDecoration(
          border: Border.all(
            color: Colors.white,
            width: 3,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}

class _NutritionRow extends StatelessWidget {
  const _NutritionRow({
    required this.label,
    required this.value,
    required this.unit,
  });

  final String label;
  final double? value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value == null ? 'Not available' : '${value!.toStringAsFixed(1)} $unit',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}