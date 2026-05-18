import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class OnboardingTitle extends StatelessWidget {
  final String title;
  final Animation<double> fadeAnimation;
  final Animation<double> scaleAnimation;
  final Animation<Offset> slideAnimation;

  const OnboardingTitle({
    super.key,
    required this.title,
    required this.fadeAnimation,
    required this.scaleAnimation,
    required this.slideAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: slideAnimation,
      child: FadeTransition(
        opacity: fadeAnimation,
        child: ScaleTransition(
          scale: scaleAnimation,
          child: ShaderMask(
            shaderCallback:
                (bounds) => LinearGradient(
                  colors: [
                    const Color(0xFF102A43),
                    AppColors.primary,
                    const Color(0xFF102A43),
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ).createShader(bounds),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                height: 1.2,
                letterSpacing: -0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
