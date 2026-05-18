import 'package:flutter/material.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/audio_transcript_segment_item.dart';

class AudioTranscriptSection extends StatelessWidget {
  final List<String> segments;
  final Map<int, String> translations;
  final int currentSegmentIndex;
  final String? selectedLanguage;
  final bool showTranslation;
  final bool isTranslating;
  final ScrollController scrollController;
  final Map<int, GlobalKey> segmentKeys;
  final Function(int) onSegmentTap;
  final Function(int) onPlaySegment;

  const AudioTranscriptSection({
    super.key,
    required this.segments,
    this.translations = const {},
    required this.currentSegmentIndex,
    this.selectedLanguage,
    this.showTranslation = false,
    this.isTranslating = false,
    required this.scrollController,
    required this.segmentKeys,
    required this.onSegmentTap,
    required this.onPlaySegment,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: segments.length,
      itemBuilder: (context, index) => AudioTranscriptSegmentItem(
        index: index,
        text: segments[index],
        isCurrentSegment: index == currentSegmentIndex,
        translatedText: translations[index],
        selectedLanguage: selectedLanguage,
        showTranslation: showTranslation,
        isTranslating: isTranslating && !translations.containsKey(index),
        onTap: () => onSegmentTap(index),
        onPlaySegment: () => onPlaySegment(index),
        itemKey: segmentKeys[index],
      ),
    );
  }
}

