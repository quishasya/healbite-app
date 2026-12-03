import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/models/food_product.dart';
import '../providers/scanner_provider.dart';
import '../providers/scanner_state.dart';
import '../widgets/scanner_camera_view.dart';
import '../widgets/scanner_bottom_sheet.dart';
import '../widgets/scanner_message_sheet.dart';
import '../widgets/scanner_header.dart';
import '../widgets/scanner_bottom_caption.dart';

class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  late final MobileScannerController _cameraController;

  bool _hasScanned = false;
  bool _torchOn = false;

  FoodProduct? _lastScannedProduct;

  @override
  void initState() {
    super.initState();

    _cameraController = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
    );
  }

  // SCANNER
  void _onDetect(BarcodeCapture capture) {
    if (_hasScanned || capture.barcodes.isEmpty) return;

    final barcode = capture.barcodes.first.rawValue;

    if (barcode == null || barcode.trim().isEmpty) {
      return;
    }

    _hasScanned = true;
    _cameraController.stop();

    ref.read(scannerProvider.notifier).scanBarcode(barcode);
  }

  // scan again
  Future<void> _scanAgain() async {
    ref.read(scannerProvider.notifier).reset();

    if (!mounted) return;

    setState(() {
      _hasScanned = false;
      _lastScannedProduct = null;
    });

    await _cameraController.start();
  }

  // restart camera
  Future<void> _restartCameraAfterSheet() async {
    if (!mounted || !_hasScanned) return;

    setState(() {
      _hasScanned = false;
      _lastScannedProduct = null;
    });

    await _cameraController.start();
  }

  // torch
  Future<void> _toggleTorch() async {
    await _cameraController.toggleTorch();

    if (!mounted) return;

    setState(() {
      _torchOn = !_torchOn;
    });
  }

  // switch camera
  Future<void> _switchCamera() async {
    await _cameraController.switchCamera();
  }

  // back
  void _goBack() {
    Navigator.of(context).maybePop();
  }

  // ask AI (chtgpt)
  Future<void> _openChatGPT() async {
    final product = _lastScannedProduct;

    if (product == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Scan produk terlebih dahulu untuk menggunakan fitur AI.',
          ),
        ),
      );
      return;
    }

    final prompt = '''
Analisis produk makanan berikut:

Nama: ${_display(product.name)}
Merek: ${_display(product.brand)}
Energi: ${_display(product.energyKcal)} kkal
Protein: ${_display(product.protein)} g
Karbohidrat: ${_display(product.carbohydrates)} g
Lemak: ${_display(product.fat)} g
Komposisi: ${_display(product.ingredients)}

Berikan jawaban singkat dengan format:

1. **Ringkasan:** Apakah produk ini termasuk pilihan yang cukup baik untuk dikonsumsi? Jelaskan secara singkat.
2. **Hal yang perlu diperhatikan:** Sebutkan kandungan atau komposisi yang perlu diperhatikan beserta alasannya.
3. **Alternatif:** Rekomendasikan 2-3 produk dari merek lain yang sejenis dengan pilihan komposisi atau nutrisi yang lebih baik.

Gunakan bahasa Indonesia yang sederhana. Nilai berdasarkan data yang tersedia, jangan mengarang informasi. Jika data tidak cukup, sampaikan keterbatasannya. Jangan memberikan klaim kesehatan yang belum terbukti.
''';

    final uri = Uri.https('chatgpt.com', '/', {'q': prompt});

    try {
      final success = await launchUrl(uri, mode: LaunchMode.platformDefault);

      if (!success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak dapat membuka ChatGPT.')),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Terjadi kesalahan saat membuka ChatGPT.'),
        ),
      );
    }
  }

  String _display(Object? value) {
    if (value == null || value.toString().trim().isEmpty) {
      return 'Tidak tersedia';
    }

    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    final scannerState = ref.watch(scannerProvider);

    ref.listen<ScannerState>(scannerProvider, (previous, next) {
      if (next.status == ScannerStatus.success && next.product != null) {
        _lastScannedProduct = next.product!;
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
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF2F8FF),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF1FCE9), Color(0xFFEAF4FF), Color(0xFFDCEBFF)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              ScannerHeader(onBack: _goBack),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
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
                      onAskAI: _openChatGPT,
                    ),
                  ),
                ),
              ),

              const ScannerBottomCaption(),
            ],
          ),
        ),
      ),
    );
  }

  // product bottom sheet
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
    ).then((_) {
      _restartCameraAfterSheet();
    });
  }

  // error bottom sheet
  void _showMessageSheet({required String title, required String message}) {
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
    ).then((_) {
      _restartCameraAfterSheet();
    });
  }

  @override
  void dispose() {
    _cameraController.dispose();
    super.dispose();
  }
}
