import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ielts_learning/helpers/enums/app_router.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';
import 'package:lottie/lottie.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    // Delay chuyển trang
    Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      context.go(AppRouter.main.path);
    });

    _controller = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: AppColors.gradientPrimaryHightLight,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animation Lottie
            Lottie.asset(
              'assets/animations/splash_app.json',
              width: width,
              controller: _controller,
              onLoaded: (composition) {
                _controller
                  ..duration = composition.duration
                  ..forward();
              },
            ),

            const SizedBox(height: 24),

            Text(
              "IELTS Learning",
              style: AppStyle.displayMedium.copyWith(
                color: AppColors.primaryDark,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              "Master your English, achieve your goals.",
              textAlign: TextAlign.center,
              style: AppStyle.buttonSecondary.copyWith(
                color: AppColors.background,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
