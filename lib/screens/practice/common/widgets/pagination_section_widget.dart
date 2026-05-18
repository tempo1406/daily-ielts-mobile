import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class PaginationSectionWidget extends StatelessWidget {
  final int currentPage;
  final int totalItems;
  final int itemsPerPage;
  final ValueChanged<int> onPageChanged;

  const PaginationSectionWidget({
    super.key,
    required this.currentPage,
    required this.totalItems,
    required this.itemsPerPage,
    required this.onPageChanged,
  });

  int get totalPages => (totalItems / itemsPerPage).ceil();

  List<dynamic> _getPageNumbers() {
    final pages = <dynamic>[];
    const maxVisible = 7;

    if (totalPages <= maxVisible) {
      for (int i = 1; i <= totalPages; i++) {
        pages.add(i);
      }
    } else {
      pages.add(1);

      int rangeStart = (currentPage - 2).clamp(2, totalPages - 4);
      int rangeEnd = (currentPage + 2).clamp(5, totalPages - 1);

      if (rangeStart > 2) {
        pages.add('...');
      }

      for (int i = rangeStart; i <= rangeEnd; i++) {
        pages.add(i);
      }

      if (rangeEnd < totalPages - 1) {
        pages.add('...');
      }

      pages.add(totalPages);
    }

    return pages;
  }

  @override
  Widget build(BuildContext context) {
    // If only 1 page, don't show pagination
    if (totalPages <= 1) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Previous Button
            PaginationArrowButton(
              icon: Icons.chevron_left_rounded,
              onTap:
                  currentPage > 1 ? () => onPageChanged(currentPage - 1) : null,
            ),

            // Page Numbers
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 4,
                children:
                    _getPageNumbers().map((item) {
                      if (item is String && item == '...') {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            '...',
                            style: AppStyle.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      }

                      final pageNum = item as int;
                      final isSelected = pageNum == currentPage;

                      return PageNumberButton(
                        number: pageNum,
                        isSelected: isSelected,
                        onTap: () => onPageChanged(pageNum),
                      );
                    }).toList(),
              ),
            ),

            // Next Button
            PaginationArrowButton(
              icon: Icons.chevron_right_rounded,
              onTap:
                  currentPage < totalPages
                      ? () => onPageChanged(currentPage + 1)
                      : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// Page Number Button
class PageNumberButton extends StatelessWidget {
  final int number;
  final bool isSelected;
  final VoidCallback onTap;

  const PageNumberButton({
    super.key,
    required this.number,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Container(
        decoration: BoxDecoration(
          gradient: isSelected ? AppColors.gradientOrangeLight : null,
          color: isSelected ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow:
              isSelected
                  ? [
                    BoxShadow(
                      color: AppColors.orange.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                  : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Text(
                number.toString(),
                style: AppStyle.bodyMedium.copyWith(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pagination Arrow Button
class PaginationArrowButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const PaginationArrowButton({super.key, required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isEnabled = onTap != null;
    return Container(
      decoration: BoxDecoration(
        color:
            isEnabled
                ? AppColors.backgroundSecondary
                : AppColors.backgroundSecondary.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color:
              isEnabled
                  ? AppColors.border.withOpacity(0.5)
                  : AppColors.border.withOpacity(0.2),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(
              icon,
              color: isEnabled ? AppColors.textPrimary : AppColors.textDisabled,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}
