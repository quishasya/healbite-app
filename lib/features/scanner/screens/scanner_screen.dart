import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../data/models/food_product.dart';
import '../providers/scanner_provider.dart';
import '../providers/scanner_state.dart';
import '../widgets/scanner_camera_view.dart';
import '../widgets/scanner_bottom_sheet.dart';
import '../widgets/scanner_message_sheet.dart';

class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() =>
      _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  late final MobileScannerController _cameraController;

  bool _hasScanned = false;
  bool _torchOn = false;

  @override
  void initState() {
    super.initState();

    _cameraController = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
    );
  }

  void _onDetect(BarcodeCapture capture) {
    if (_hasScanned) return;

    if (capture.barcodes.isEmpty) return;

    final barcode = capture.barcodes.first.rawValue;

    if (barcode == null || barcode.trim().isEmpty) {
      return;
    }

    _hasScanned = true;

    _cameraController.stop();

    ref.read(scannerProvider.notifier).scanBarcode(barcode);
  }

  Future<void> _scanAgain() async {
    ref.read(scannerProvider.notifier).reset();

    if (!mounted) return;

    setState(() {
      _hasScanned = false;
    });

    await _cameraController.start();
  }

  Future<void> _toggleTorch() async {
    await _cameraController.toggleTorch();

    if (!mounted) return;

    setState(() {
      _torchOn = !_torchOn;
    });
  }

  Future<void> _switchCamera() async {
    await _cameraController.switchCamera();
  }

  void _goBack() {
    Navigator.of(context).maybePop();
  }

  @override
  void dispose() {
    _cameraController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scannerState = ref.watch(scannerProvider);

    ref.listen<ScannerState>(
      scannerProvider,
      (previous, next) {
        if (next.status == ScannerStatus.success &&
            next.product != null) {
          _showProductSheet(next.product!);
        }

        if (next.status == ScannerStatus.notFound) {
          _showMessageSheet(
            title: 'Produk tidak ditemukan',
            message:
                'Data produk ini belum tersedia di database. Kamu bisa mencoba scan produk lain.',
          );
        }

        if (next.status == ScannerStatus.error) {
          _showMessageSheet(
            title: 'Terjadi kesalahan',
            message:
                'Gagal mengambil data produk. Coba periksa koneksi internet kamu.',
          );
        }
      },
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF2F8FF),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF1FCE9),
              Color(0xFFEAF4FF),
              Color(0xFFDCEBFF),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  12,
                  20,
                  18,
                ),
                child: SizedBox(
                  height: 48,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Text(
                        'Scanner',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF173B60),
                        ),
                      ),

                      Align(
                        alignment: Alignment.centerLeft,
                        child: Material(
                          color: Colors.white.withValues(
                            alpha: 0.75,
                          ),
                          shape: const CircleBorder(),
                          child: InkWell(
                            onTap: _goBack,
                            customBorder: const CircleBorder(),
                            child: const SizedBox(
                              width: 44,
                              height: 44,
                              child: Icon(
                                Icons.arrow_back_rounded,
                                color: Color(0xFF173B60),
                                size: 23,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Camera preview
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x180B3B68),
                          blurRadius: 20,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ScannerCameraView(
                      controller: _cameraController,
                      onDetect: _onDetect,
                      torchOn: _torchOn,
                      isLoading: scannerState.isLoading,
                      onToggleTorch: _toggleTorch,
                      onSwitchCamera: _switchCamera,
                    ),
                  ),
                ),
              ),

              // Bottom caption
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  28,
                  18,
                  28,
                  24,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.qr_code_scanner_rounded,
                      color: Color(0xFF426B91),
                      size: 18,
                    ),

                    const SizedBox(width: 8),

                    Flexible(
                      child: Text(
                        'Scan barcode untuk mengetahui informasi makanan',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: const Color(0xFF426B91)
                              .withValues(alpha: 0.9),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showProductSheet(FoodProduct product) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return ScannerProductBottomSheet(
          product: product,
          onScanAgain: () {
            Navigator.pop(sheetContext);
            _scanAgain();
          },
        );
      },
    );
  }

  void _showMessageSheet({
    required String title,
    required String message,
  }) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return ScannerMessageSheet(
          title: title,
          message: message,
          onTryAgain: () {
            Navigator.pop(sheetContext);
            _scanAgain();
          },
        );
      },
    );
  }
}
