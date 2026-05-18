import 'package:ielts_learning/screens/auth/widgets/login_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/gens/assets.gen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Top left decoration
          Positioned(
            top: -30,
            left: -30,
            child: Assets.images.topLeftDecoration
                .svg(width: 200, height: 200)
                .animate()
                .fadeIn(delay: 400.ms, duration: 1000.ms)
                .scale(
                  begin: const Offset(0.7, 0.7),
                  end: const Offset(1.0, 1.0),
                  duration: 1000.ms,
                ),
          ),

          // Top right decoration
          Positioned(
            top: -50,
            right: -50,
            child: Assets.images.purpleGeometricDecoration
                .svg(width: 200, height: 200)
                .animate()
                .fadeIn(delay: 600.ms, duration: 1000.ms)
                .scale(
                  begin: const Offset(0.8, 0.8),
                  end: const Offset(1.0, 1.0),
                  duration: 1000.ms,
                ),
          ),

          // Bottom left decoration
          Positioned(
            bottom: -30,
            left: -60,
            child: Transform.rotate(
                  angle: 3.14159, // 180 degrees
                  child: Assets.images.purpleGeometricDecoration.svg(
                    width: 150,
                    height: 150,
                  ),
                )
                .animate()
                .fadeIn(delay: 800.ms, duration: 1000.ms)
                .scale(
                  begin: const Offset(0.9, 0.9),
                  end: const Offset(1.0, 1.0),
                  duration: 1000.ms,
                ),
          ),

          // Main content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 60),
                  // App Logo
                  Container(
                    width: 100,
                    height: 100,
                    decoration: const BoxDecoration(shape: BoxShape.circle),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/icons/app_logo.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ).animate().scale(
                    delay: 200.ms,
                    duration: 600.ms,
                    curve: Curves.elasticOut,
                  ),

                  const SizedBox(height: 16),

                  // Brand slogan
                  const Text(
                    'Your daily IELTS companion',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w300,
                      letterSpacing: 0.8,
                    ),
                  ).animate().fadeIn(delay: 250.ms, duration: 600.ms),

                  const SizedBox(height: 20),

                  // Title
                  Text(
                    'Log In',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primary,
                    ),
                  ).animate().fadeIn(delay: 300.ms, duration: 600.ms),

                  const SizedBox(height: 12),

                  // Subtitle
                  const Text(
                    'Log in to continue your journey',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                      height: 1.6,
                      fontWeight: FontWeight.w400,
                    ),
                  ).animate().fadeIn(delay: 400.ms, duration: 600.ms),

                  const SizedBox(height: 40),

                  // Login Form Component
                  const LoginForm()
                      .animate()
                      .fadeIn(delay: 500.ms, duration: 800.ms)
                      .slideY(
                        begin: 0.3,
                        end: 0,
                        duration: 800.ms,
                        curve: Curves.easeOutCubic,
                      ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
