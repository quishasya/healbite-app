import 'package:flutter/material.dart';
import 'welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _showWelcome = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _showWelcome = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showWelcome) {
      return const WelcomeScreen();
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Image.asset(
          'assets/logo-h.png', // sesuaikan dengan nama file logo di folder assets/ kamu
          width: 110,
        ),
      ),
    );
  }
}