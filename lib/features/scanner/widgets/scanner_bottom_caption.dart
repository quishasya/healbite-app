import 'package:flutter/material.dart';

class ScannerBottomCaption extends StatelessWidget {
  const ScannerBottomCaption({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 18, 28, 24),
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
                color: const Color(0xFF426B91).withValues(alpha: 0.9),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
