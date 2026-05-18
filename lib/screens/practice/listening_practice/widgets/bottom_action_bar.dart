import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class BottomActionBarData {
  final int selectedLessonsCount;
  final bool isShuffled;
  final VoidCallback onToggleShuffle;
  final VoidCallback onStartSelectedLessons;

  BottomActionBarData({
    required this.selectedLessonsCount,
    required this.isShuffled,
    required this.onToggleShuffle,
    required this.onStartSelectedLessons,
  });
}

class BottomActionBar extends StatefulWidget {
  final BottomActionBarData data;
  const BottomActionBar({super.key, required this.data});

  @override
  State<BottomActionBar> createState() => _BottomActionBarState();
}

class _BottomActionBarState extends State<BottomActionBar> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.backgroundSecondary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${widget.data.selectedLessonsCount} selected',
              style: AppStyle.bodySmall.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: widget.data.onToggleShuffle,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color:
                    widget.data.isShuffled
                        ? AppColors.primary
                        : AppColors.backgroundSecondary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.shuffle,
                color:
                    widget.data.isShuffled
                        ? Colors.white
                        : AppColors.textSecondary,
                size: 20,
              ),
            ),
          ),
          const Spacer(),
          ElevatedButton(
            onPressed:
                widget.data.selectedLessonsCount == 0
                    ? null
                    : widget.data.onStartSelectedLessons,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 0,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.play_arrow, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Start',
                  style: AppStyle.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
