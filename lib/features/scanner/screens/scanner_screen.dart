import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:healbite_app/core/widgets/main_nav_shell.dart';
import '../data/models/food_product.dart';
import '../data/services/chatgpt_prompt_service.dart';
import '../providers/scanner_provider.dart';
import '../providers/scanner_state.dart';
import '../widgets/scanner_camera_view.dart';
import '../widgets/scanner_bottom_sheet.dart';
import '../widgets/scanner_message_sheet.dart';
import '../widgets/scanner_header.dart';
import '../widgets/scanner_bottom_caption.dart';
import '../services/scan_history_services.dart';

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

  final _historyService = ScanHistoryService();

  @override
  void initState() {
    super.initState();

    _cameraController = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
    );
  }

  // scanner
  void _onDetect(BarcodeCapture capture) {
    if (_hasScanned || capture.barcodes.isEmpty) return;

    final barcode = capture.barcodes.first.rawValue;

    if (barcode == null || barcode.trim().isEmpty) {
      return;
    }
    _hasScanned = true;
    _lastScannedProduct = null;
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

  // restart
  Future<void> _resumeScannerAfterSheet() async {
    if (!mounted || !_hasScanned) return;

    ref.read(scannerProvider.notifier).reset();
    setState(() {
      _hasScanned = false;
      // Jangan hapus _lastScannedProduct di sini.
      // Data produk masih diperlukan oleh fitur AI.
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
    ref.read(navIndexProvider.notifier).state = 0;
  }

  // ask AI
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

    final prompt = ChatGPTPromptService.generatePrompt(product);
    final uri = Uri.https(
      'chatgpt.com',
      '/',
      {'q': prompt},
    );

    try {
      final success = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak dapat membuka ChatGPT.'),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error membuka ChatGPT: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Terjadi kesalahan saat membuka ChatGPT.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scannerState = ref.watch(scannerProvider);

    ref.listen<ScannerState>(scannerProvider, (previous, next) async {
      if (next.status == ScannerStatus.success && next.product != null) {
        _lastScannedProduct = next.product!;

        // Tunggu hasil cek pemicu & simpan ke Firestore
        final scanResult = await _historyService.saveScanResult(next.product!);

        if (!mounted) return;
        _showProductSheet(next.product!, warningMessage: scanResult.warning);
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

  // product sheet bottom
  void _showProductSheet(FoodProduct product, {String? warningMessage}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return ScannerProductBottomSheet(
          product: product,
          warningMessage: warningMessage,
          onScanAgain: () {
            Navigator.pop(sheetContext);
            _scanAgain();
          },
        );
      },
    ).then((_) {
      _resumeScannerAfterSheet();
    });
  }

  // error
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
    ).then((_) {
      _resumeScannerAfterSheet();
    });
  }

  @override
  void dispose() {
    _cameraController.dispose();
    super.dispose();
  }
}