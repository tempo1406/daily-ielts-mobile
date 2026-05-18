import 'package:flutter/material.dart';

class OnboardingDescription extends StatelessWidget {
  final String description;
  final Animation<double> fadeAnimation;
  final Animation<double> scaleAnimation;

  const OnboardingDescription({
    super.key,
    required this.description,
    required this.fadeAnimation,
    required this.scaleAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: fadeAnimation,
      child: ScaleTransition(
        scale: scaleAnimation,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              color: const Color(0xFF627D98).withOpacity(0.9),
              height: 1.6,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ),
    );
  }
}
