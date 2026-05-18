import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class AudioTranscriptSegmentItem extends StatelessWidget {
  final int index;
  final String text;
  final bool isCurrentSegment;
  final String? translatedText;
  final String? selectedLanguage;
  final bool showTranslation;
  final bool isTranslating;
  final VoidCallback onTap;
  final VoidCallback onPlaySegment;
  final GlobalKey? itemKey;

  const AudioTranscriptSegmentItem({
    super.key,
    required this.index,
    required this.text,
    required this.isCurrentSegment,
    this.translatedText,
    this.selectedLanguage,
    this.showTranslation = false,
    this.isTranslating = false,
    required this.onTap,
    required this.onPlaySegment,
    this.itemKey,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      key: itemKey,
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isCurrentSegment ? AppColors.blue.withOpacity(0.1) : AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isCurrentSegment ? AppColors.blue : AppColors.border.withOpacity(0.3),
          width: isCurrentSegment ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Segment header with play button
              Row(
                children: [
                  Text(
                    'Segment ${index + 1}',
                    style: AppStyle.labelMedium.copyWith(
                      color: isCurrentSegment ? AppColors.blue : AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: onPlaySegment,
                    icon: Icon(
                      Icons.play_circle_outline,
                      color: AppColors.blue,
                      size: 24,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
              
              const SizedBox(height: 6),
              
              // Segment text
              Text(
                text,
                style: AppStyle.bodyMedium.copyWith(
                  fontSize: 16,
                  height: 1.5,
                  color: AppColors.textPrimary,
                  fontWeight: isCurrentSegment ? FontWeight.w500 : FontWeight.normal,
                ),
              ),
              
              // Translation (if enabled)
              if (showTranslation && selectedLanguage != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.border.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: isTranslating
                      ? Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(AppColors.blue),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Đang dịch...',
                              style: AppStyle.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        )
                      : translatedText != null
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.translate,
                                  size: 16,
                                  color: AppColors.textSecondary,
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
                            )
                          : Text(
                              text,
                              style: AppStyle.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

