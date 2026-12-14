import 'dart:async';

import 'package:flutter/material.dart';

import 'login_page.dart';

class SplashScreenPage extends StatefulWidget {
  const SplashScreenPage({super.key});

  @override
  State<SplashScreenPage> createState() => _SplashScreenPageState();
}

class _SplashScreenPageState extends State<SplashScreenPage> {
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();

    _navigationTimer = Timer(const Duration(seconds: 6), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF3E2723),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/logo_air_sign_coffe.png',
                width: 180,
                height: 180,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.coffee_rounded,
                  size: 110,
                  color: Color(0xFFFFF8E1),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'AIR SIGN COFFE',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  color: Color(0xFFFFF8E1),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Good Coffee, Good Mood',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Color(0xFFD7CCC8)),
              ),
              const SizedBox(height: 32),
              const CircularProgressIndicator(color: Color(0xFFFFF8E1)),
            ],
          ),
        ),
      ),
    );
  }
}
