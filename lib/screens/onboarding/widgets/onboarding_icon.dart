import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class OnboardingIcon extends StatelessWidget {
  final IconData icon;
  final Animation<double> scaleAnimation;
  final Animation<double> rotateAnimation;
  final Animation<double> pulseAnimation;

  const OnboardingIcon({
    super.key,
    required this.icon,
    required this.scaleAnimation,
    required this.rotateAnimation,
    required this.pulseAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: scaleAnimation,
      child: Transform.scale(
        scale: pulseAnimation.value,
        child: Transform.rotate(
          angle: rotateAnimation.value,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primary.withOpacity(0.8),
                  AppColors.accent.withOpacity(0.6),
                ],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.15),
                  blurRadius: 25,
                  offset: const Offset(0, 10),
                ),
                BoxShadow(
                  color: AppColors.accent.withOpacity(0.1),
                  blurRadius: 35,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Icon(icon, size: 36, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
