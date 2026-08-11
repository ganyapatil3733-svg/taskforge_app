import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../utils/app_colors.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  final void Function(ThemeMode) onThemeChanged;

  const SplashScreen({super.key, required this.onThemeChanged});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // ================= GO TO ONBOARDING =================

    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,

        MaterialPageRoute(
          builder: (context) =>
              OnboardingScreen(onThemeChanged: widget.onThemeChanged),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,

        decoration: const BoxDecoration(gradient: AppColors.primaryGradient),

        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              // ================= APP ICON =================
              const Icon(
                Icons.task_alt_rounded,
                size: 100,
                color: Colors.white,
              ).animate().fadeIn(duration: 800.ms).scale(duration: 800.ms),

              const SizedBox(height: 20),

              // ================= APP NAME =================
              const Text(
                    "Task Management",

                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                  .animate()
                  .fadeIn(delay: 300.ms, duration: 800.ms)
                  .slideY(begin: 0.4, duration: 700.ms),

              const SizedBox(height: 10),

              // ================= SUBTITLE =================
              const Text(
                "Organize Your Daily Work",

                style: TextStyle(color: Colors.white70, fontSize: 16),
              ).animate().fadeIn(delay: 600.ms),

              const SizedBox(height: 60),

              // ================= LOADING =================
              const SizedBox(
                width: 35,
                height: 35,

                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 3,
                ),
              ).animate().fadeIn(delay: 800.ms),
            ],
          ),
        ),
      ),
    );
  }
}
