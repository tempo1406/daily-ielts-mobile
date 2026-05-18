import 'package:flutter/material.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/transcript_segment_item.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class TranscriptSection extends StatelessWidget {
  final List<String> segments;
  final int currentSegmentIndex;
  final String? selectedLanguage;
  final bool showTranslation;
  final ScrollController scrollController;
  final Map<int, GlobalKey> segmentKeys;
  final Function(int) onSegmentTap;

  const TranscriptSection({
    super.key,
    required this.segments,
    required this.currentSegmentIndex,
    this.selectedLanguage,
    this.showTranslation = false,
    required this.scrollController,
    required this.segmentKeys,
    required this.onSegmentTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.backgroundSecondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              children: [
                Text(
                  'Transcript',
                  style: AppStyle.headingSmall.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                if (showTranslation && selectedLanguage != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      selectedLanguage!,
                      style: AppStyle.labelSmall.copyWith(
                        color: AppColors.blue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: segments.length,
              itemBuilder: (context, index) => TranscriptSegmentItem(
                index: index,
                text: segments[index],
                isCurrentSegment: index == currentSegmentIndex,
                translatedText: showTranslation ? segments[index] : null,
                showTranslation: showTranslation,
                onTap: () => onSegmentTap(index),
                itemKey: segmentKeys[index],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

