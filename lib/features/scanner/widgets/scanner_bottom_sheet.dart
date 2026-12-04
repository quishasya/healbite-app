import 'package:flutter/material.dart';

import '../data/models/food_product.dart';

const Color healbiteBlue = Color(0xFF0866FF);
const Color healbiteNavy = Color(0xFF153B61);
const Color healbiteBackground = Color(0xFFF8FAFF);

class ScannerProductBottomSheet extends StatelessWidget {
  const ScannerProductBottomSheet({
    super.key,
    required this.product,
    required this.onScanAgain,
    this.onViewDetail,
    this.warningMessage,
  });

  final FoodProduct product;
  final VoidCallback onScanAgain;
  final VoidCallback? onViewDetail;
  final String? warningMessage;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Container(
      height: screenHeight * 0.68,
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            // Drag handle
            Container(
              width: 42,
              height: 5,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(10),
              ),
            ),

            const SizedBox(height: 22),

            // Product header
            ScannerProductHeader(product: product),

            const SizedBox(height: 18),

            const Divider(color: Color(0xFFE7E7E7), height: 1),

            const SizedBox(height: 12),

            // Product information
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  // Kotak Peringatan Pemicu Lambung (Muncul jika tidak aman)
                  // Kotak Status Keamanan (Muncul Hijau jika Aman, Oranye jika Waspada)
                  if (warningMessage != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: warningMessage!.startsWith('Aman')
                            ? const Color(0xFFF4FCF6) // Hijau lembut
                            : const Color(0xFFFFF4E5), // Oranye lembut
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: warningMessage!.startsWith('Aman')
                              ? const Color(0xFF28A65A) // Border Hijau
                              : const Color(0xFFFFB74D), // Border Oranye
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            warningMessage!.startsWith('Aman')
                                ? Icons.check_circle_rounded
                                : Icons.warning_amber_rounded,
                            color: warningMessage!.startsWith('Aman')
                                ? const Color(0xFF28A65A)
                                : const Color(0xB45309),
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              warningMessage!,
                              style: TextStyle(
                                color: warningMessage!.startsWith('Aman')
                                    ? const Color(0xFF1E7E34)
                                    : const Color(0xFFB45309),
                                fontWeight: FontWeight.w600,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  const ScannerInfoCard(
                    icon: Icons.check_circle_rounded,
                    iconColor: Color(0xFF28A65A),
                    backgroundColor: Color(0xFFF4FCF6),
                    title: 'Ringkasan Nutrisi',
                    description:
                        'Informasi nutrisi ditampilkan berdasarkan data produk yang tersedia.',
                  ),

                  const SizedBox(height: 12),

                  ScannerInfoCard(
                    icon: Icons.info_rounded,
                    iconColor: const Color(0xFF202020),
                    title: 'Tentang Makanan',
                    description: product.ingredients?.trim().isNotEmpty == true
                        ? product.ingredients!
                        : 'Informasi komposisi belum tersedia.',
                  ),

                  const SizedBox(height: 12),

                  const ScannerInfoCard(
                    icon: Icons.lightbulb_rounded,
                    iconColor: Color(0xFFFFB800),
                    title: 'Tips Konsumsi',
                    description:
                        'Perhatikan ukuran porsi dan variasikan makanan dengan pilihan bergizi lainnya.',
                  ),

                  const SizedBox(height: 8),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Bottom action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onScanAgain,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Scan Lagi'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: healbiteBlue,
                      side: const BorderSide(color: healbiteBlue, width: 1.5),
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: ElevatedButton.icon(
                    onPressed:
                        onViewDetail ?? () => _showProductDetail(context),
                    icon: const Icon(Icons.more_vert_rounded, size: 18),
                    label: const Text('Lihat Detail'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: healbiteBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showProductDetail(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Detail Produk'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _DetailItem(title: 'Nama Produk', value: product.name),
                _DetailItem(title: 'Merek', value: product.brand ?? '-'),
                _DetailItem(title: 'Barcode', value: product.barcode),
                _DetailItem(
                  title: 'Energi',
                  value: _formatNutrient(product.energyKcal, 'kkal'),
                ),
                _DetailItem(
                  title: 'Protein',
                  value: _formatNutrient(product.protein, 'g'),
                ),
                _DetailItem(
                  title: 'Karbohidrat',
                  value: _formatNutrient(product.carbohydrates, 'g'),
                ),
                _DetailItem(
                  title: 'Lemak',
                  value: _formatNutrient(product.fat, 'g'),
                ),
                _DetailItem(
                  title: 'Komposisi',
                  value: product.ingredients?.isNotEmpty == true
                      ? product.ingredients!
                      : 'Belum tersedia',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  String _formatNutrient(double? value, String unit) {
    if (value == null) return 'Belum tersedia';
    return '${value.toStringAsFixed(1)} $unit';
  }
}

class ScannerProductHeader extends StatelessWidget {
  const ScannerProductHeader({super.key, required this.product});

  final FoodProduct product;

  @override
  Widget build(BuildContext context) {
    final hasImage = product.imageUrl?.isNotEmpty == true;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Product image
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: const Color(0xFFF4F6FA),
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(
                color: Color(0x16000000),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: !hasImage
              ? const Icon(
                  Icons.fastfood_rounded,
                  size: 42,
                  color: healbiteBlue,
                )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.network(
                    product.imageUrl!,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) {
                      return const Icon(
                        Icons.fastfood_rounded,
                        size: 42,
                        color: healbiteBlue,
                      );
                    },
                  ),
                ),
        ),

        const SizedBox(width: 16),

        // Product name and nutrition
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 18,
                  height: 1.2,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF171717),
                ),
              ),

              const SizedBox(height: 6),

              Text(
                product.brand?.isNotEmpty == true
                    ? product.brand!
                    : 'Informasi makanan',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFF999999), fontSize: 13),
              ),

              const SizedBox(height: 12),

              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ScannerNutritionChip(
                    label: 'Kkal',
                    value: product.energyKcal,
                    icon: Icons.local_fire_department_rounded,
                    iconColor: const Color(0xFFFF7777),
                  ),
                  ScannerNutritionChip(
                    label: 'Protein',
                    value: product.protein,
                    icon: Icons.water_drop_rounded,
                    iconColor: const Color(0xFF64A5FF),
                  ),
                  ScannerNutritionChip(
                    label: 'Karbo',
                    value: product.carbohydrates,
                    icon: Icons.grain_rounded,
                    iconColor: const Color(0xFFFFC34D),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ScannerNutritionChip extends StatelessWidget {
  const ScannerNutritionChip({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
  });

  final String label;
  final double? value;
  final IconData icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFDCEAFF),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13, color: iconColor),
              const SizedBox(width: 4),
              Text(
                value == null ? '-' : value!.toStringAsFixed(0),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF202020),
                ),
              ),
            ],
          ),

          const SizedBox(height: 2),

          Text(
            label,
            style: const TextStyle(fontSize: 10, color: Color(0xFF8A8A8A)),
          ),
        ],
      ),
    );
  }
}

class ScannerInfoCard extends StatelessWidget {
  const ScannerInfoCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
    this.backgroundColor = Colors.white,
  });

  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF202020),
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.3,
                    color: Color(0xFF303030),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  const _DetailItem({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(fontSize: 14, color: Color(0xFF202020)),
          ),
        ],
      ),
    );
  }
}
