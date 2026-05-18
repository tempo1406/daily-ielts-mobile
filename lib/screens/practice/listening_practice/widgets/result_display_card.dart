import 'package:flutter/material.dart';

class ResultDisplayCard extends StatelessWidget {
  final bool isCorrect;
  final List<Map<String, dynamic>> wordComparison;
  final double textSize;

  const ResultDisplayCard({
    super.key,
    required this.isCorrect,
    required this.wordComparison,
    required this.textSize,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isCorrect ? Colors.green.shade50 : Colors.red.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCorrect ? Colors.green.shade200 : Colors.red.shade200,
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ResultHeader(isCorrect: isCorrect),
          const SizedBox(height: 16),
          Text(
            'Correct Answer:',
            style: TextStyle(
              fontSize: textSize - 2,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          _WordComparisonDisplay(
            wordComparison: wordComparison,
            textSize: textSize,
          ),
        ],
      ),
    );
  }
}

class _ResultHeader extends StatelessWidget {
  final bool isCorrect;

  const _ResultHeader({required this.isCorrect});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          isCorrect ? Icons.check_circle : Icons.cancel,
          color: isCorrect ? Colors.green.shade700 : Colors.red.shade700,
          size: 28,
        ),
        const SizedBox(width: 8),
        Text(
          isCorrect ? 'Correct!' : 'Incorrect',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: isCorrect ? Colors.green.shade700 : Colors.red.shade700,
          ),
        ),
      ],
    );
  }
}

class _WordComparisonDisplay extends StatelessWidget {
  final List<Map<String, dynamic>> wordComparison;
  final double textSize;

  const _WordComparisonDisplay({
    required this.wordComparison,
    required this.textSize,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children:
          wordComparison.map((wordInfo) {
            return _WordChip(
              word: wordInfo['word'] as String,
              isCorrect: wordInfo['isCorrect'] as bool,
              isMissing: wordInfo['isMissing'] as bool,
              textSize: textSize,
            );
          }).toList(),
    );
  }
}

class _WordChip extends StatelessWidget {
  final String word;
  final bool isCorrect;
  final bool isMissing;
  final double textSize;

  const _WordChip({
    required this.word,
    required this.isCorrect,
    required this.isMissing,
    required this.textSize,
  });

  Color get _backgroundColor {
    if (isCorrect) return Colors.green.shade100;
    if (isMissing) return Colors.orange.shade100;
    return Colors.red.shade100;
  }

  Color get _textColor {
    if (isCorrect) return Colors.green.shade700;
    if (isMissing) return Colors.orange.shade700;
    return Colors.red.shade700;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        isMissing ? '****' : word,
        style: TextStyle(
          fontSize: textSize,
          fontWeight: FontWeight.w500,
          color: _textColor,
        ),
      ),
    );
  }
}
