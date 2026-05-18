import 'package:flutter/material.dart';

class HighlightedFeedbackWidget extends StatelessWidget {
  final String feedbackText;

  const HighlightedFeedbackWidget({super.key, required this.feedbackText});

  List<TextSpan> _parseAndHighlightText(String text) {
    final spans = <TextSpan>[];
    int lastIndex = 0;
    int i = 0;

    while (i < text.length) {
      if (text[i] == "'") {
        if (i > lastIndex) {
          spans.add(
            TextSpan(
              text: text.substring(lastIndex, i),
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 15,
                height: 1.6,
              ),
            ),
          );
        }

        int quoteStart = i;
        i++;
        int contentStart = i;

        while (i < text.length) {
          if (text[i] == "'") {
            if (i + 1 >= text.length ||
                !RegExp(r'[a-zA-Z]').hasMatch(text[i + 1])) {
              final quotedText = text.substring(contentStart, i);
              spans.add(
                TextSpan(
                  text: "'$quotedText'",
                  style: const TextStyle(
                    color: Color(0xFFFF9800),
                    fontSize: 15,
                    height: 1.6,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
              i++;
              lastIndex = i;
              break;
            }
          }
          i++;
        }

        if (i >= text.length && lastIndex == quoteStart) {
          spans.add(
            TextSpan(
              text: text.substring(quoteStart),
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 15,
                height: 1.6,
              ),
            ),
          );
          lastIndex = text.length;
          break;
        }
      } else {
        i++;
      }
    }

    if (lastIndex < text.length) {
      spans.add(
        TextSpan(
          text: text.substring(lastIndex),
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 15,
            height: 1.6,
          ),
        ),
      );
    }

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final spans = _parseAndHighlightText(feedbackText);

    return RichText(text: TextSpan(children: spans));
  }
}
