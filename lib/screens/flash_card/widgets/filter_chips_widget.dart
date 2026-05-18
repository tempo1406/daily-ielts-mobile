import 'package:flutter/material.dart';
import 'package:ielts_learning/models/enums/vocabulary_type.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class FilterChipsWidget extends StatelessWidget {
  final String? selectedStatus;
  final Function(VocabularyStatusEnum) onStatusChanged;

  const FilterChipsWidget({
    super.key,
    required this.selectedStatus,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _FilterChip(
            label: 'All',
            isSelected: selectedStatus == VocabularyStatusEnum.all.value,
            onTap: () => onStatusChanged(VocabularyStatusEnum.all),
            icon: Icons.grid_view_rounded,
          ),
          const SizedBox(width: 12),
          _FilterChip(
            label: 'Learning',
            isSelected: selectedStatus == VocabularyStatusEnum.learning.value,
            onTap: () => onStatusChanged(VocabularyStatusEnum.learning),
            icon: Icons.school_rounded,
            color: Colors.orange,
          ),
          const SizedBox(width: 12),
          _FilterChip(
            label: 'Learned',
            isSelected: selectedStatus == VocabularyStatusEnum.learned.value,
            onTap: () => onStatusChanged(VocabularyStatusEnum.learned),
            icon: Icons.check_circle_rounded,
            color: Colors.green,
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData icon;
  final Color? color;
  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.icon,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final chipColor = color ?? AppColors.primary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? chipColor : Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color:
                isSelected
                    ? chipColor
                    : AppColors.textSecondary.withAlpha((0.2 * 255).toInt()),
            width: 1.5,
          ),
          boxShadow:
              isSelected
                  ? [
                    BoxShadow(
                      color: chipColor.withAlpha((0.3 * 255).toInt()),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ]
                  : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color:
                  isSelected
                      ? Colors.white
                      : AppColors.textSecondary.withAlpha((0.6 * 255).toInt()),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color:
                    isSelected
                        ? Colors.white
                        : AppColors.textSecondary.withAlpha(
                          (0.8 * 255).toInt(),
                        ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
