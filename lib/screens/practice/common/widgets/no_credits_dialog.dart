import 'package:flutter/material.dart';

class NoCreditsDialog extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onBuyCredits;

  const NoCreditsDialog({
    super.key,
    this.title = 'Out of Credits',
    this.message =
        'You\'re out of credits. Please purchase more to continue practicing.',
    this.onBuyCredits,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: Color(0xFFF9B208),
            size: 28,
          ),
          const SizedBox(width: 12),
          Text(title),
        ],
      ),
      content: Text(message, style: const TextStyle(fontSize: 16)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            if (onBuyCredits != null) {
              onBuyCredits!();
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF9B208),
          ),
          child: const Text('Buy Credits'),
        ),
      ],
    );
  }
}

void showNoCreditsDialog(
  BuildContext context, {
  String title = 'Out of Credits',
  String message =
      'You\'re out of credits. Please purchase more to continue practicing.',
  VoidCallback? onBuyCredits,
}) {
  showDialog(
    context: context,
    builder:
        (context) => NoCreditsDialog(
          title: title,
          message: message,
          onBuyCredits: onBuyCredits,
        ),
  );
}
