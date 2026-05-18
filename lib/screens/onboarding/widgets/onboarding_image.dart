import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class OnBoardingData {
  final String imageUrl;
  final String title;
  final String description;
  final IconData icon;
  final Color gradientStart;
  final Color gradientEnd;

  const OnBoardingData({
    required this.imageUrl,
    required this.title,
    required this.description,
    required this.icon,
    required this.gradientStart,
    required this.gradientEnd,
  });
}

class OnboardingImage extends StatelessWidget {
  final OnBoardingData data;
  final double screenWidth;
  final Animation<double> fadeAnimation;
  final Animation<double> scaleAnimation;
  final Animation<double> rotationAnimation;
  final Animation<Offset> slideAnimation;
  final Animation<double> pulseAnimation;
  final double pageOffset;

  const OnboardingImage({
    super.key,
    required this.data,
    required this.screenWidth,
    required this.fadeAnimation,
    required this.scaleAnimation,
    required this.rotationAnimation,
    required this.slideAnimation,
    required this.pulseAnimation,
    required this.pageOffset,
  });

  @override
  Widget build(BuildContext context) {
    final blurAmount = (pageOffset.abs() * 5).clamp(0.0, 5.0);
    final imageOpacity = (1 - (pageOffset.abs() * 0.8)).clamp(0.0, 1.0);

    return FadeTransition(
      opacity: fadeAnimation,
      child: SlideTransition(
        position: slideAnimation,
        child: Transform.rotate(
          angle: rotationAnimation.value,
          child: ScaleTransition(
            scale: scaleAnimation,
            child: Container(
              width: screenWidth * 0.6,
              height: screenWidth * 0.6,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 40,
                    offset: const Offset(0, 20),
                    spreadRadius: -5,
                  ),
                  BoxShadow(
                    color: AppColors.accent.withOpacity(0.2),
                    blurRadius: 60,
                    offset: const Offset(0, 30),
                    spreadRadius: -10,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: Stack(
                  children: [
                    // Main image
                    Opacity(opacity: imageOpacity, child: _buildImage()),
                    // Shimmer overlay effect
                    _buildShimmerOverlay(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImage() {
    // Check if the image is SVG or other format
    if (data.imageUrl.endsWith('.svg')) {
      return SvgPicture.asset(
        data.imageUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    } else {
      // For PNG, JPG, etc.
      return Image.asset(
        data.imageUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) => _buildErrorWidget(),
      );
    }
  }

  Widget _buildErrorWidget() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withOpacity(0.3),
            AppColors.accent.withOpacity(0.3),
          ],
        ),
      ),
      child: Icon(data.icon, size: 100, color: AppColors.primary),
    );
  }

  Widget _buildLoadingWidget() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.background,
            AppColors.primaryLight.withOpacity(0.3),
          ],
        ),
      ),
      child: Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
          strokeWidth: 3,
        ),
      ),
    );
  }

  Widget _buildShimmerOverlay() {
    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withOpacity(0.0),
              Colors.white.withOpacity(0.1 * pulseAnimation.value - 0.1),
              Colors.white.withOpacity(0.0),
            ],
          ),
        ),
      ),
    );
  }
}
