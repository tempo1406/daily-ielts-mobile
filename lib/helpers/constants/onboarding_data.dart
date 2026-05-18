import 'package:flutter/material.dart';
import 'package:ielts_learning/screens/onboarding/widgets/onboarding_image.dart';

final List<OnBoardingData> onBoardingPage = [
  OnBoardingData(
    imageUrl: 'assets/images/onboarding/board1.svg',
    title: 'Master All 4 Skills',
    description:
        'Comprehensive practice for Listening, Reading, Writing, and Speaking',
    icon: Icons.school_outlined,
    gradientStart: const Color(0xFFF0F4F8),
    gradientEnd: const Color(0xFFF0F4F8),
  ),
  OnBoardingData(
    imageUrl: 'assets/images/onboarding/board2.svg',
    title: 'Track Your Progress',
    description:
        'Monitor your improvement with detailed analytics and insights',
    icon: Icons.trending_up_outlined,
    gradientStart: const Color(0xFFF0F4F8),
    gradientEnd: const Color(0xFFF0F4F8),
  ),
  OnBoardingData(
    imageUrl: 'assets/images/onboarding/board3.svg',
    title: 'Achieve Your Goals',
    description:
        'Join thousands of students who reached their target IELTS score',
    icon: Icons.emoji_events_outlined,
    gradientStart: const Color(0xFFF0F4F8),
    gradientEnd: const Color(0xFFF0F4F8),
  ),
];
