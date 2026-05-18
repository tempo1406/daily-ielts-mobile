import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class EmptyStateWidget extends StatelessWidget {
  final String? filterStatus;

  const EmptyStateWidget({
    super.key,
    this.filterStatus,
  });

  @override
  Widget build(BuildContext context) {
    String message;
    IconData icon;

    if (filterStatus != null) {
      message = 'No $filterStatus vocabularies yet';
      icon = Icons.search_off_rounded;
    } else {
      message = 'No vocabularies yet';
      icon = Icons.library_books_rounded;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 80,
            color: AppColors.textSecondary.withAlpha((0.3 * 255).toInt()),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary.withAlpha((0.6 * 255).toInt()),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start adding vocabularies to practice',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary.withAlpha((0.5 * 255).toInt()),
            ),
          ),
        ],
      ),
    );
  }
}

