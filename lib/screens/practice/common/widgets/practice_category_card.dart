import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class PracticeCategoryCard extends StatelessWidget {
  final String icon;
  final String title;
  final String? description; // Optional
  final bool isSelected;
  final VoidCallback onTap;
  final Color accentColor;

  const PracticeCategoryCard({
    super.key,
    required this.icon,
    required this.title,
    this.description, // Optional
    required this.isSelected,
    required this.onTap,
    this.accentColor = const Color(0xFFF9B208),
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        gradient:
            isSelected
                ? LinearGradient(
                  colors: [
                    accentColor.withOpacity(0.15),
                    accentColor.withOpacity(0.08),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
                : null,
        color: isSelected ? null : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? accentColor : const Color(0xFFE5E5E5),
          width: isSelected ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color:
                isSelected
                    ? accentColor.withOpacity(0.15)
                    : Colors.black.withOpacity(0.04),
            blurRadius: isSelected ? 12 : 8,
            offset: Offset(0, isSelected ? 6 : 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon with background
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors:
                          isSelected
                              ? [accentColor, accentColor.withOpacity(0.85)]
                              : [
                                AppColors.textSecondary.withOpacity(0.1),
                                AppColors.textSecondary.withOpacity(0.05),
                              ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(icon, style: const TextStyle(fontSize: 24)),
                  ),
                ),
                const SizedBox(height: 8),
                // Title
                Text(
                  title,
                  style: AppStyle.bodyMedium.copyWith(
                    fontWeight:
                        description != null ? FontWeight.bold : FontWeight.w600,
                    color: AppColors.textPrimary,
                    fontSize: description != null ? 13 : 12,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: description != null ? 1 : 2,
                  overflow: TextOverflow.ellipsis,
                ),
                // Description (optional)
                if (description != null) ...[
                  const SizedBox(height: 3),
                  Flexible(
                    child: Text(
                      description!,
                      style: AppStyle.bodySmall.copyWith(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                        height: 1.2,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
