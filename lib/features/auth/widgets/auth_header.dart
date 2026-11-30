import 'package:flutter/material.dart';

class AuthHeader extends StatelessWidget {
  final String imagePath;
  final double height;

  const AuthHeader({
    super.key,
    required this.imagePath,
    this.height = 110,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Image.asset(
        imagePath,
        height: height,
        fit: BoxFit.contain,
      ),
    );
  }
}