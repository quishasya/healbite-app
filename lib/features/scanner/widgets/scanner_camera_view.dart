import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'scanner_camera_controls.dart';
import 'scanner_overlay.dart';

class ScannerCameraView extends StatelessWidget {
  const ScannerCameraView({
    super.key,
    required this.controller,
    required this.onDetect,
    required this.torchOn,
    required this.isLoading,
    required this.onToggleTorch,
    required this.onSwitchCamera,
  });

  final MobileScannerController controller;
  final void Function(BarcodeCapture) onDetect;
  final bool torchOn;
  final bool isLoading;
  final VoidCallback onToggleTorch;
  final VoidCallback onSwitchCamera;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Camera preview
          MobileScanner(controller: controller, onDetect: onDetect),

          // Dark overlay and scan frame
          const ScannerOverlay(),

          // Sparkle button
          Positioned(
            top: 18,
            right: 18,
            child: _SparkleButton(onTap: onToggleTorch),
          ),

          // Scan instruction
          const Positioned(
            left: 20,
            right: 20,
            bottom: 112,
            child: Text(
              'Arahkan barcode makanan ke dalam frame',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                shadows: [Shadow(color: Colors.black54, blurRadius: 8)],
              ),
            ),
          ),

          // Camera controls
          Positioned(
            left: 0,
            right: 0,
            bottom: 24,
            child: ScannerCameraControls(
              torchOn: torchOn,
              onToggleTorch: onToggleTorch,
              onSwitchCamera: onSwitchCamera,
            ),
          ),

          // Loading overlay
          if (isLoading)
            Container(
              color: Colors.black54,
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 16),
                    Text(
                      'Mencari informasi makanan...',
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SparkleButton extends StatelessWidget {
  const _SparkleButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF153B61),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: const SizedBox(
          width: 48,
          height: 48,
          child: Icon(
            Icons.auto_awesome_rounded,
            color: Colors.white,
            size: 23,
          ),
        ),
      ),
    );
  }
}
