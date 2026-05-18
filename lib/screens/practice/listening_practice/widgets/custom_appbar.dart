import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? backButtonText;
  final VoidCallback? onFilterTap;
  final VoidCallback? onBackTap;
  final bool showBackButton;
  final bool showFilterButton;
  final Color? backgroundColor;
  final Color? titleColor;
  final Color? backButtonColor;
  final Color? filterButtonColor;
  final Color? foregroundColor;
  final Widget? customLeading;
  final List<Widget>? customActions;
  final bool centerTitle;
  final double? toolbarHeight;
  final double? elevation;

  const CustomAppBar({
    super.key,
    required this.title,
    this.backButtonText,
    this.onFilterTap,
    this.onBackTap,
    this.showBackButton = false,
    this.showFilterButton = false,
    this.backgroundColor,
    this.titleColor,
    this.backButtonColor,
    this.filterButtonColor,
    this.foregroundColor,
    this.customLeading,
    this.customActions,
    this.centerTitle = true,
    this.toolbarHeight,
    this.elevation = 0,
  });

  // Constructor cho AppBar đơn giản (như CustomAppBar cũ)
  const CustomAppBar.simple({
    super.key,
    required this.title,
    this.titleColor = AppColors.background,
    this.backgroundColor = AppColors.blueLight,
    this.foregroundColor = AppColors.background,
    this.centerTitle = true,
    this.toolbarHeight = 50,
    this.elevation = 0,
    this.showBackButton = false,
    this.showFilterButton = false,
    this.backButtonText,
    this.onFilterTap,
    this.onBackTap,
    this.backButtonColor,
    this.filterButtonColor,
    this.customLeading,
    this.customActions,
  });

  // Constructor cho AppBar với back button và filter (như CustomListeningAppBar)
  const CustomAppBar.withActions({
    super.key,
    required this.title,
    this.backButtonText = 'Practice',
    this.onFilterTap,
    this.onBackTap,
    this.showBackButton = true,
    this.showFilterButton = true,
    this.backgroundColor = AppColors.blueLight,
    this.titleColor = AppColors.textPrimary,
    this.backButtonColor = AppColors.blue,
    this.filterButtonColor = AppColors.blue,
    this.foregroundColor,
    this.centerTitle = true,
    this.toolbarHeight,
    this.elevation = 0,
    this.customLeading,
    this.customActions,
  });

  @override
  Size get preferredSize => Size.fromHeight(toolbarHeight ?? kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: backgroundColor,
      elevation: elevation ?? 0,
      leading: _buildLeading(context),
      title: _buildTitle(),
      centerTitle: centerTitle,
      actions: _buildActions(),
      foregroundColor: foregroundColor,
      toolbarHeight: toolbarHeight,
    );
  }

  Widget? _buildLeading(BuildContext context) {
    if (customLeading != null) return customLeading;
    if (!showBackButton) return null;

    return GestureDetector(
      onTap: onBackTap ?? () => context.pop(),
      child: Container(
        padding: const EdgeInsets.all(8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.chevron_left,
              color: backButtonColor ?? AppColors.blue,
              size: 24,
            ),
            if (backButtonText != null) ...[
              const SizedBox(width: 4),
              Text(
                backButtonText!,
                style: AppStyle.bodyMedium.copyWith(
                  color: backButtonColor ?? AppColors.blue,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      title,
      style: AppStyle.headingSmall.copyWith(
        color: titleColor ?? AppColors.textPrimary,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  List<Widget>? _buildActions() {
    if (customActions != null) return customActions;
    if (!showFilterButton) return null;

    return [
      GestureDetector(
        onTap: onFilterTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            'Filter',
            style: AppStyle.bodyMedium.copyWith(
              color: filterButtonColor ?? AppColors.blue,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    ];
  }
}
