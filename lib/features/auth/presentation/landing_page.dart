
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({
    super.key,
    required this.onGetStarted,
  });

  final VoidCallback onGetStarted;

  static const Color primaryGreen = Color(0xFF79C47E);

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  @override
  void initState() {
    super.initState();

    // Automatically proceed to Login after 2 seconds.
    Timer(const Duration(seconds: 2), () {
      if (mounted) {
        widget.onGetStarted();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LandingPage.primaryGreen,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.spa,
                color: Colors.white,
                size: 85,
              ),
              const SizedBox(height: 8),
              Text(
                'SoilSAFE',
                style: GoogleFonts.outfit(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
