import 'package:flutter/material.dart';
import 'package:ielts_learning/screens/progress/widgets/level_badge_widget.dart';
import 'package:ielts_learning/screens/progress/widgets/level_details_bottom_sheet.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class ProgressAppBar extends StatefulWidget implements PreferredSizeWidget {
  final AnimationController? badgeAnimationController;
  final Animation<double>? badgeScaleAnimation;

  const ProgressAppBar({
    super.key,
    this.badgeAnimationController,
    this.badgeScaleAnimation,
  });

  @override
  State<ProgressAppBar> createState() => _ProgressAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _ProgressAppBarState extends State<ProgressAppBar> {
  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      centerTitle: true,
      leadingWidth: 90,
      leading: Padding(
        padding: const EdgeInsets.only(left: 16),
        child: Align(
          alignment: Alignment.centerLeft,
          child:
              widget.badgeScaleAnimation != null
                  ? AnimatedBuilder(
                    animation: widget.badgeScaleAnimation!,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: widget.badgeScaleAnimation!.value,
                        child: child,
                      );
                    },
                    child: LevelBadgeWidget(
                      onTap: () {
                        widget.badgeAnimationController?.forward(from: 0);
                        LevelDetailsBottomSheet.show(context);
                      },
                    ),
                  )
                  : LevelBadgeWidget(
                    onTap: () {
                      widget.badgeAnimationController?.forward(from: 0);
                      LevelDetailsBottomSheet.show(context);
                    },
                  ),
        ),
      ),
      title: Text(
        'Your Progress',
        style: AppStyle.headingMedium.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.bold,
        ),
      ),
      actions: [
        IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primaryLight.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.calendar_today_rounded,
              color: AppColors.primary,
              size: 20,
            ),
          ),
          onPressed: () async {
            final DateTimeRange? picked = await showDateRangePicker(
              context: context,
              firstDate: DateTime(2020),
              lastDate: DateTime.now(),
              initialDateRange: DateTimeRange(
                start: DateTime.now().subtract(const Duration(days: 7)),
                end: DateTime.now(),
              ),
              builder: (context, child) {
                return Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: const ColorScheme.light(
                      primary: AppColors.primary,
                      onPrimary: Colors.white,
                      surface: Colors.white,
                      onSurface: AppColors.textPrimary,
                    ),
                    textButtonTheme: TextButtonThemeData(
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
                      ),
                    ),
                  ),
                  child: child!,
                );
              },
            );

            if (picked != null) {
              // TODO: Update data based on selected date range
              debugPrint(
                'Selected date range: ${picked.start} - ${picked.end}',
              );
            }
          },
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}
