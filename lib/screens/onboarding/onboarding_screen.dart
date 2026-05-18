import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ielts_learning/core/di/injection.dart';
import 'package:ielts_learning/data/sources/locals/onboarding_storage.dart';
import 'package:ielts_learning/helpers/constants/onboarding_data.dart';
import 'package:ielts_learning/helpers/enums/app_router.dart';
import 'package:ielts_learning/screens/onboarding/widgets/onboarding_page.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onSkip() {
    _markSplashAsSeen();
    context.go(AppRouter.login.path);
  }

  void _onNext() {
    if (_currentPage < onBoardingPage.length - 1) {
      _pageController.animateToPage(
        _currentPage + 1,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _markSplashAsSeen();
      context.go(AppRouter.login.path);
    }
  }

  void _markSplashAsSeen() {
    final splashStorage = getIt<OnboardingStorage>();
    splashStorage.setHasSeenOnboarding(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              onBoardingPage[_currentPage].gradientStart,
              onBoardingPage[_currentPage].gradientEnd,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Skip button
              Padding(
                padding: const EdgeInsets.only(top: 16, right: 16),
                child: Align(
                  alignment: Alignment.topRight,
                  child: AnimatedOpacity(
                    opacity:
                        _currentPage < onBoardingPage.length - 1 ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 300),
                    child: TextButton(
                      onPressed: _onSkip,
                      child: const Text(
                        'Skip',
                        style: TextStyle(
                          color: Color(0xFF627D98),
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Be VN',
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // PageView
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  physics: const BouncingScrollPhysics(),
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemCount: onBoardingPage.length,
                  itemBuilder: (context, index) {
                    return AnimatedBuilder(
                      animation: _pageController,
                      builder: (context, child) {
                        double pageValue = 0.0;
                        if (_pageController.hasClients &&
                            _pageController.position.haveDimensions) {
                          pageValue =
                              (_pageController.page ??
                                  _currentPage.toDouble()) -
                              index;
                        }
                        return OnBoardingPage(
                          data: onBoardingPage[index],
                          pageValue: pageValue,
                        );
                      },
                    );
                  },
                ),
              ),

              // Page indicator
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: SmoothPageIndicator(
                  controller: _pageController,
                  count: onBoardingPage.length,
                  effect: const ExpandingDotsEffect(
                    dotHeight: 8,
                    dotWidth: 8,
                    activeDotColor: AppColors.accent,
                    dotColor: Color(0xFFD1D5DB),
                    spacing: 10,
                    expansionFactor: 4,
                  ),
                ),
              ),

              // Next button
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 32,
                ),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 300),
                  builder: (context, value, child) {
                    return Transform.scale(
                      scale: 0.95 + (0.05 * value),
                      child: SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _onNext,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            foregroundColor: AppColors.background,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 8,
                            shadowColor: AppColors.accent.withOpacity(0.4),
                          ),
                          child: Center(
                            child: Text(
                              _currentPage < onBoardingPage.length - 1
                                  ? 'Next'
                                  : 'Get Started',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
