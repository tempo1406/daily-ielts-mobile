import 'dart:math' as math;
import 'package:flutter/material.dart';

mixin OnboardingAnimationMixin<T extends StatefulWidget>
    on State<T>, TickerProviderStateMixin<T> {
  // Animation Controllers
  late AnimationController mainController;
  late AnimationController pulseController;
  late AnimationController rotateController;

  // Image Animations
  late Animation<double> fadeAnimation;
  late Animation<double> scaleAnimation;
  late Animation<double> rotationAnimation;
  late Animation<Offset> slideAnimation;

  // Icon Animations
  late Animation<double> iconScaleAnimation;
  late Animation<double> iconRotateAnimation;
  late Animation<double> iconPulseAnimation;

  // Title Animations
  late Animation<double> titleFadeAnimation;
  late Animation<double> titleScaleAnimation;
  late Animation<Offset> titleSlideAnimation;

  // Description Animations
  late Animation<double> descFadeAnimation;
  late Animation<double> descScaleAnimation;

  // Animation controllers
  void initializeControllers() {
    mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    rotateController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
  }

  void initializeAnimations() {
    // === IMAGE ANIMATIONS ===
    fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: mainController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOutQuart),
      ),
    );

    scaleAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(
        parent: mainController,
        curve: const Interval(0.0, 0.7, curve: Curves.elasticOut),
      ),
    );

    rotationAnimation = Tween<double>(begin: -0.1, end: 0.0).animate(
      CurvedAnimation(
        parent: mainController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
      ),
    );

    slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: mainController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutCubic),
      ),
    );

    // === ICON ANIMATIONS ===
    iconScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: mainController,
        curve: const Interval(0.3, 0.8, curve: Curves.easeOutBack),
      ),
    );

    iconRotateAnimation = Tween<double>(begin: 0.0, end: 2 * math.pi).animate(
      CurvedAnimation(parent: rotateController, curve: Curves.easeInOutCubic),
    );

    iconPulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(pulseController);

    // === TITLE ANIMATIONS ===
    titleFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: mainController,
        curve: const Interval(0.4, 0.8, curve: Curves.easeOut),
      ),
    );

    titleScaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: mainController,
        curve: const Interval(0.4, 0.9, curve: Curves.easeOutBack),
      ),
    );

    titleSlideAnimation = Tween<Offset>(
      begin: const Offset(-0.5, 0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: mainController,
        curve: const Interval(0.4, 0.9, curve: Curves.easeOutCubic),
      ),
    );

    // === DESCRIPTION ANIMATIONS ===
    descFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: mainController,
        curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
      ),
    );

    descScaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: mainController,
        curve: const Interval(0.5, 1.0, curve: Curves.easeOutQuart),
      ),
    );
  }

  /// Start animations
  void startAnimations() {
    mainController.forward();
    rotateController.forward();
  }

  /// Dispose
  void disposeControllers() {
    mainController.dispose();
    pulseController.dispose();
    rotateController.dispose();
  }

  /// Get merged animation listenable
  Listenable get mergedAnimations =>
      Listenable.merge([mainController, pulseController, rotateController]);
}
