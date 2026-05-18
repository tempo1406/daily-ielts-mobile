import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';


class VietnameseSentenceCard extends StatelessWidget {
  final String sentence;
  final Color? accentColor;
  final double? fontSize;

  const VietnameseSentenceCard({
    super.key,
    required this.sentence,
    this.accentColor,
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    final color = accentColor ?? const Color(0xFFF9B208);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withOpacity(0.1),
            color.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        sentence,
        style: AppStyle.headingSmall.copyWith(
          fontSize: fontSize ?? 20,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
          height: 1.5,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
