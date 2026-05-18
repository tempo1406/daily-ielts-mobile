import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class PlaylistNavigationBar extends StatelessWidget {
  final int currentIndex;
  final int totalItems;
  final String currentTitle;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  const PlaylistNavigationBar({
    super.key,
    required this.currentIndex,
    required this.totalItems,
    required this.currentTitle,
    this.onPrevious,
    this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: AppColors.border.withOpacity(0.3)),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onPrevious,
            icon: Icon(
              Icons.skip_previous,
              color: onPrevious != null ? AppColors.blue : AppColors.textSecondary,
            ),
          ),
          
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${currentIndex + 1} / $totalItems',
                  style: AppStyle.labelSmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  currentTitle,
                  style: AppStyle.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          
          IconButton(
            onPressed: onNext,
            icon: Icon(
              Icons.skip_next,
              color: onNext != null ? AppColors.blue : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

