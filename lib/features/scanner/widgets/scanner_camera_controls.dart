import 'package:flutter/material.dart';

class ScannerCameraControls extends StatelessWidget {
  const ScannerCameraControls({
    super.key,
    required this.torchOn,
    required this.onToggleTorch,
    required this.onSwitchCamera,
  });

  final bool torchOn;
  final VoidCallback onToggleTorch;
  final VoidCallback onSwitchCamera;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Switch camera button
        _CameraSideButton(
          icon: Icons.cameraswitch_rounded,
          onTap: onSwitchCamera,
        ),

        const SizedBox(width: 28),

        // Scanner indicator
        Container(
          width: 76,
          height: 76,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2.5),
          ),
          child: Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            child: const Center(
              child: Icon(
                Icons.qr_code_scanner_rounded,
                color: Color(0xFF0866FF),
                size: 30,
              ),
            ),
          ),
        ),

        const SizedBox(width: 28),

        // Flash button
        _CameraSideButton(
          icon: torchOn
              ? Icons.flashlight_on_rounded
              : Icons.flashlight_off_rounded,
          onTap: onToggleTorch,
        ),
      ],
    );
  }
}

class _CameraSideButton extends StatelessWidget {
  const _CameraSideButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.18),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.65),
              width: 1,
            ),
          ),
          child: Icon(icon, color: Colors.white, size: 25),
        ),
      ),
    );
  }
}
