import 'package:flutter/material.dart';

class ImageReminderWidget extends StatelessWidget {
  final List<String> images;
  final String? message;

  const ImageReminderWidget({super.key, required this.images, this.message});

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.visibility, color: Colors.green[600], size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message ?? 'Refer to the image above for this question',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
