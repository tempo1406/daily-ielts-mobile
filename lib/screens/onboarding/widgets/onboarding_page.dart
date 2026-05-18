import 'package:flutter/material.dart';
import 'package:ielts_learning/screens/onboarding/widgets/onboarding_description.dart';
import 'package:ielts_learning/screens/onboarding/widgets/onboarding_icon.dart';
import 'package:ielts_learning/screens/onboarding/widgets/onboarding_image.dart';
import 'package:ielts_learning/screens/onboarding/widgets/onboarding_title.dart';
import 'package:ielts_learning/screens/onboarding/animations/onboarding_animation_mixin.dart';

class OnBoardingPage extends StatefulWidget {
  final OnBoardingData data;
  final double pageValue;

  const OnBoardingPage({super.key, required this.data, this.pageValue = 0.0});

  @override
  State<OnBoardingPage> createState() => _OnBoardingPageState();
}

class _OnBoardingPageState extends State<OnBoardingPage>
    with TickerProviderStateMixin, OnboardingAnimationMixin {
  @override
  void initState() {
    super.initState();
    initializeControllers();
    initializeAnimations();
    startAnimations();
  }

  @override
  void dispose() {
    disposeControllers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final pageOffset = widget.pageValue;
    final isCurrentPage = pageOffset.abs() < 0.5;

    final opacity = (1 - pageOffset.abs().clamp(0.0, 1.0));
    final scale = (1 - (pageOffset.abs() * 0.3)).clamp(0.7, 1.0);
    final rotationY = pageOffset * 0.5;

    return AnimatedBuilder(
      animation: mergedAnimations,
      builder: (context, child) {
        return Opacity(
          opacity: opacity,
          child: Transform(
            transform:
                Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateY(rotationY)
                  ..scale(scale),
            alignment: Alignment.center,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Image
                  if (isCurrentPage)
                    OnboardingImage(
                      data: widget.data,
                      screenWidth: screenWidth,
                      fadeAnimation: fadeAnimation,
                      scaleAnimation: scaleAnimation,
                      rotationAnimation: rotationAnimation,
                      slideAnimation: slideAnimation,
                      pulseAnimation: iconPulseAnimation,
                      pageOffset: pageOffset,
                    )
                  else
                    SizedBox(
                      width: screenWidth * 0.6,
                      height: screenWidth * 0.6,
                    ),

                  const SizedBox(height: 48),

                  // Icon
                  if (isCurrentPage)
                    OnboardingIcon(
                      icon: widget.data.icon,
                      scaleAnimation: iconScaleAnimation,
                      rotateAnimation: iconRotateAnimation,
                      pulseAnimation: iconPulseAnimation,
                    )
                  else
                    const SizedBox(height: 76),

                  const SizedBox(height: 32),

                  // Title
                  if (isCurrentPage)
                    OnboardingTitle(
                      title: widget.data.title,
                      fadeAnimation: titleFadeAnimation,
                      scaleAnimation: titleScaleAnimation,
                      slideAnimation: titleSlideAnimation,
                    )
                  else
                    const SizedBox(),

                  const SizedBox(height: 16),

                  // Description
                  if (isCurrentPage)
                    OnboardingDescription(
                      description: widget.data.description,
                      fadeAnimation: descFadeAnimation,
                      scaleAnimation: descScaleAnimation,
                    )
                  else
                    const SizedBox(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
