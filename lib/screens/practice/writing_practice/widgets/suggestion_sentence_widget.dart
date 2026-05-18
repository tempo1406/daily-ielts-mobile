import 'package:flutter/material.dart';

class SuggestionSentenceWidget extends StatelessWidget {
  final String suggestionSentence;

  const SuggestionSentenceWidget({super.key, required this.suggestionSentence});

  List<TextSpan> _parseAndFormatText(String text) {
    final spans = <TextSpan>[];
    final pattern = RegExp(r'(\w+)\s*\(([^)]+)\)');
    int lastIndex = 0;

    for (final match in pattern.allMatches(text)) {
      // Add text before the match
      if (match.start > lastIndex) {
        spans.add(
          TextSpan(
            text: text.substring(lastIndex, match.start),
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 16,
              height: 1.5,
            ),
          ),
        );
      }

      // Add correct word with orange color
      final correctWord = match.group(1) ?? '';
      spans.add(
        TextSpan(
          text: correctWord,
          style: const TextStyle(
            color: Color(0xFFFF9800), // Orange color
            fontSize: 16,
            height: 1.5,
            fontWeight: FontWeight.bold,
          ),
        ),
      );

      // Add space before incorrect word
      spans.add(
        const TextSpan(
          text: ' ',
          style: TextStyle(color: Colors.black87, fontSize: 16, height: 1.5),
        ),
      );

      // Add incorrect word with red strikethrough
      final incorrectWord = match.group(2) ?? '';
      spans.add(
        TextSpan(
          text: '($incorrectWord)',
          style: const TextStyle(
            color: Colors.red,
            fontSize: 16,
            height: 1.5,
            decoration: TextDecoration.lineThrough,
            decorationColor: Colors.red,
            decorationThickness: 2,
          ),
        ),
      );

      lastIndex = match.end;
    }

    // Add remaining text
    if (lastIndex < text.length) {
      spans.add(
        TextSpan(
          text: text.substring(lastIndex),
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 16,
            height: 1.5,
          ),
        ),
      );
    }

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final spans = _parseAndFormatText(suggestionSentence);

    return RichText(text: TextSpan(children: spans));
  }
}
