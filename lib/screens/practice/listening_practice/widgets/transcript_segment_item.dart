import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class TranscriptSegmentItem extends StatelessWidget {
  final int index;
  final String text;
  final bool isCurrentSegment;
  final String? translatedText;
  final bool showTranslation;
  final VoidCallback onTap;
  final GlobalKey? itemKey;

  const TranscriptSegmentItem({
    super.key,
    required this.index,
    required this.text,
    required this.isCurrentSegment,
    this.translatedText,
    this.showTranslation = false,
    required this.onTap,
    this.itemKey,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: itemKey,
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isCurrentSegment 
              ? AppColors.blue.withOpacity(0.12)
              : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isCurrentSegment 
                ? AppColors.blue
                : AppColors.border.withOpacity(0.2),
            width: isCurrentSegment ? 2 : 1,
          ),
          boxShadow: isCurrentSegment 
              ? [
                  BoxShadow(
                    color: AppColors.blue.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isCurrentSegment 
                        ? AppColors.blue
                        : AppColors.textSecondary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '#${index + 1}',
                    style: AppStyle.labelSmall.copyWith(
                      color: isCurrentSegment ? Colors.white : AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.play_circle_outline,
                  color: AppColors.blue,
                  size: 22,
                ),
              ],
            ),
            
            const SizedBox(height: 10),
            
            Text(
              text,
              style: AppStyle.bodyMedium.copyWith(
                fontSize: 15,
                height: 1.5,
                color: AppColors.textPrimary,
                fontWeight: isCurrentSegment ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            
            if (showTranslation && translatedText != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.backgroundSecondary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.translate,
                      color: AppColors.textSecondary,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        translatedText!,
                        style: AppStyle.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          fontStyle: FontStyle.italic,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

