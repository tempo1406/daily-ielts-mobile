import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class ListeningAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String backButtonText;
  final VoidCallback? onFilterTap;
  final bool showBackButton;
  final bool showFilterButton;

  const ListeningAppBar({
    super.key,
    required this.title,
    this.backButtonText = 'Practice',
    this.onFilterTap,
    this.showBackButton = true,
    this.showFilterButton = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: showBackButton ? _buildBackButton(context) : null,
      title: _buildTitle(),
      centerTitle: true,
      actions: showFilterButton ? [_buildFilterButton()] : null,
    );
  }

  Widget _buildBackButton(BuildContext context) {
    return GestureDetector(
      onTap: () => context.pop(),
      child: Container(
        padding: const EdgeInsets.all(8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.chevron_left, color: AppColors.blue, size: 24),
            const SizedBox(width: 4),
            Text(
              backButtonText,
              style: AppStyle.bodyMedium.copyWith(
                color: AppColors.blue,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      title,
      style: AppStyle.headingSmall.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildFilterButton() {
    return GestureDetector(
      onTap: onFilterTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text(
          'Filter',
          style: AppStyle.bodyMedium.copyWith(
            color: AppColors.blue,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
