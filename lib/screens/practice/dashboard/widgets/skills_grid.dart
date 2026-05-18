import 'package:flutter/material.dart';
import 'package:ielts_learning/helpers/enums/app_router.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class SkillsGrid extends StatelessWidget {
  final Function(String) onNavigateToSkill;

  const SkillsGrid({super.key, required this.onNavigateToSkill});

  @override
  Widget build(BuildContext context) {
    final skills = [
      {
        'icon': Icons.headphones_rounded,
        'title': 'Listening',
        'subtitle': 'Practice with audio',
        'questionsCount': '40 Questions',
        'estimatedTime': '30 min',
        'backgroundColor': AppColors.blue,
        'onTap':
            () => onNavigateToSkill(AppRouter.listeningPracticeCategories.path),
      },
      {
        'icon': Icons.menu_book_rounded,
        'title': 'Reading',
        'subtitle': 'Comprehension test',
        'questionsCount': '40 Questions',
        'estimatedTime': '60 min',
        'backgroundColor': AppColors.red,
        'onTap': () => onNavigateToSkill(AppRouter.readingIelts.path),
      },
      {
        'icon': Icons.edit_rounded,
        'title': 'Writing',
        'subtitle': 'Essay & reports',
        'questionsCount': '2 Tasks',
        'estimatedTime': '60 min',
        'backgroundColor': AppColors.green,
        'onTap':
            () => onNavigateToSkill(
              AppRouter.writingPractice.buildPath(
                params: {'practiceId': 'writing-1'},
              ),
            ),
      },
      {
        'icon': Icons.mic_rounded,
        'title': 'Speaking',
        'subtitle': 'Voice practice',
        'questionsCount': '3 Parts',
        'estimatedTime': '15 min',
        'backgroundColor': AppColors.orange,
        'onTap': () => onNavigateToSkill(AppRouter.speakingTest.path),
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16, // Tăng spacing
        crossAxisSpacing: 16, // Tăng spacing
        childAspectRatio: 0.68, // Điều chỉnh tỷ lệ cho design mới
      ),
      itemCount: skills.length,
      itemBuilder: (context, index) {
        final skill = skills[index];
        return _buildSkillCard(
          context,
          icon: skill['icon'] as IconData,
          title: skill['title'] as String,
          subtitle: skill['subtitle'] as String,
          questionsCount: skill['questionsCount'] as String,
          estimatedTime: skill['estimatedTime'] as String,
          backgroundColor: skill['backgroundColor'] as Color,
          onTap: skill['onTap'] as VoidCallback,
        );
      },
    );
  }

  Widget _buildSkillCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String questionsCount,
    required String estimatedTime,
    required Color backgroundColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              colors: [
                backgroundColor.withValues(alpha: 0.1),
                backgroundColor.withValues(alpha: 0.05),
                Colors.white,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              stops: const [0.0, 0.3, 1.0],
            ),
            border: Border.all(
              color: backgroundColor.withValues(alpha: 0.2),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: backgroundColor.withValues(alpha: 0.15),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Background geometric pattern
              Positioned(
                top: -30,
                right: -30,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        backgroundColor.withValues(alpha: 0.1),
                        backgroundColor.withValues(alpha: 0.03),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: -20,
                left: -20,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        backgroundColor.withValues(alpha: 0.08),
                        backgroundColor.withValues(alpha: 0.02),
                      ],
                    ),
                  ),
                ),
              ),

              // Main content
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Floating icon with glassmorphism
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          colors: [
                            backgroundColor.withValues(alpha: 0.9),
                            backgroundColor.withValues(alpha: 0.7),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: backgroundColor.withValues(alpha: 0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                          BoxShadow(
                            color: Colors.white.withValues(alpha: 0.1),
                            blurRadius: 1,
                            offset: const Offset(0, 1),
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Icon(icon, color: Colors.white, size: 26),
                    ),

                    const SizedBox(height: 20),

                    // Title with custom styling
                    Text(
                      title,
                      style: AppStyle.subHeadingMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        letterSpacing: -0.5,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      subtitle,
                      style: AppStyle.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        letterSpacing: 0.2,
                      ),
                    ),

                    const Spacer(),

                    // Modern info cards
                    Column(
                      children: [
                        _buildInfoRow(
                          Icons.quiz_outlined,
                          questionsCount,
                          backgroundColor,
                        ),
                        const SizedBox(height: 6),
                        _buildInfoRow(
                          Icons.schedule_rounded,
                          estimatedTime,
                          backgroundColor,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Shimmer overlay effect on tap
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.0),
                        Colors.white.withValues(alpha: 0.03),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, size: 14, color: color.withValues(alpha: 0.8)),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: AppStyle.bodySmall.copyWith(
              color: color.withValues(alpha: 0.9),
              fontWeight: FontWeight.w600,
              fontSize: 11,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ],
    );
  }
}
