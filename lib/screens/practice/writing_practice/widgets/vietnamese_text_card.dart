import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';
import '../../../../models/writing_practice_model.dart';

class VietnameseTextCard extends StatelessWidget {
  final List<Sentence> sentences;
  final int currentIndex;

  const VietnameseTextCard({
    super.key,
    required this.sentences,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.blue.withOpacity(0.05),
            AppColors.blue.withOpacity(0.02),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.blue.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with icon
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: AppColors.gradientBlueLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.translate_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Vietnamese Text',
                style: AppStyle.subHeadingMedium.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Rich text with highlighted current sentence
          RichText(
            text: TextSpan(
              style: AppStyle.bodyMedium.copyWith(
                height: 1.8,
                color: AppColors.textPrimary,
              ),
              children:
                  sentences.map((sentence) {
                    final isCurrent = sentence.index == currentIndex;
                    return TextSpan(
                      text:
                          sentence.vietnameseText +
                          (sentence.index < sentences.length - 1 ? ' ' : ''),
                      style: TextStyle(
                        color:
                            isCurrent ? AppColors.error : AppColors.textPrimary,
                        fontWeight:
                            isCurrent ? FontWeight.bold : FontWeight.normal,
                      ),
                    );
                  }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
