import 'package:flutter/material.dart';


class QuitExerciseDialog extends StatelessWidget {
  final String title;
  final String content;

  const QuitExerciseDialog({
    super.key,
    this.title = 'Quit Exercise?',
    this.content = 'Your progress will be saved.',
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: Text(content),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(); // Close dialog
            Navigator.of(context).pop(); // Return to previous screen
          },
          child: const Text('Quit'),
        ),
      ],
    );
  }
}

void showQuitExerciseDialog(
  BuildContext context, {
  String title = 'Quit Exercise?',
  String content = 'Your progress will be saved.',
}) {
  showDialog(
    context: context,
    builder: (context) => QuitExerciseDialog(
      title: title,
      content: content,
    ),
  );
}
