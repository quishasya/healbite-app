import 'package:flutter/material.dart';

class ScannerOverlay extends StatelessWidget {
  const ScannerOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(
      painter: _ScannerOverlayPainter(),
      size: Size.infinite,
    );
  }
}

class _ScannerOverlayPainter extends CustomPainter {
  const _ScannerOverlayPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Overlay gelap di seluruh area kamera
    final overlayPaint = Paint()..color = Colors.black.withValues(alpha: 0.28);

    final frameWidth = size.width * 0.72;
    const frameHeight = 190.0;

    final frameRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height * 0.43),
      width: frameWidth,
      height: frameHeight,
    );

    final frameRRect = RRect.fromRectAndRadius(
      frameRect,
      const Radius.circular(28),
    );

    // Membuat area frame menjadi transparan
    final backgroundPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    final framePath = Path()..addRRect(frameRRect);

    final overlayPath = Path.combine(
      PathOperation.difference,
      backgroundPath,
      framePath,
    );

    canvas.drawPath(overlayPath, overlayPaint);

    // Garis sudut frame scan
    final cornerPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    const cornerLength = 44.0;
    const cornerRadius = 28.0;

    final left = frameRect.left;
    final right = frameRect.right;
    final top = frameRect.top;
    final bottom = frameRect.bottom;

    // Top left
    final topLeftPath = Path()
      ..moveTo(left, top + cornerLength)
      ..lineTo(left, top + cornerRadius)
      ..quadraticBezierTo(left, top, left + cornerRadius, top)
      ..lineTo(left + cornerLength, top);

    // Top right
    final topRightPath = Path()
      ..moveTo(right - cornerLength, top)
      ..lineTo(right - cornerRadius, top)
      ..quadraticBezierTo(right, top, right, top + cornerRadius)
      ..lineTo(right, top + cornerLength);

    // Bottom left
    final bottomLeftPath = Path()
      ..moveTo(left, bottom - cornerLength)
      ..lineTo(left, bottom - cornerRadius)
      ..quadraticBezierTo(left, bottom, left + cornerRadius, bottom)
      ..lineTo(left + cornerLength, bottom);

    // Bottom right
    final bottomRightPath = Path()
      ..moveTo(right - cornerLength, bottom)
      ..lineTo(right - cornerRadius, bottom)
      ..quadraticBezierTo(right, bottom, right, bottom - cornerRadius)
      ..lineTo(right, bottom - cornerLength);

    canvas.drawPath(topLeftPath, cornerPaint);
    canvas.drawPath(topRightPath, cornerPaint);
    canvas.drawPath(bottomLeftPath, cornerPaint);
    canvas.drawPath(bottomRightPath, cornerPaint);
  }

  @override
  bool shouldRepaint(covariant _ScannerOverlayPainter oldDelegate) {
    return false;
  }
}
