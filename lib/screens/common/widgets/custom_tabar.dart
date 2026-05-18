import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class CustomTabBar extends StatelessWidget {
  final TabController tabController;
  final ValueChanged<int>? onTabChanged;
  final List<String> tabLabels;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final Color? indicatorColor;
  final Color? labelColor;
  final Color? unselectedLabelColor;
  final TextStyle? labelStyle;
  final TextStyle? unselectedLabelStyle;
  final double? borderRadius;
  final double? indicatorBorderRadius;
  final List<BoxShadow>? indicatorShadow;
  final bool showIndicator;
  final TabBarIndicatorSize? indicatorSize;

  const CustomTabBar({
    super.key,
    required this.tabController,
    required this.tabLabels,
    this.onTabChanged,
    this.margin,
    this.padding,
    this.backgroundColor,
    this.indicatorColor,
    this.labelColor,
    this.unselectedLabelColor,
    this.labelStyle,
    this.unselectedLabelStyle,
    this.borderRadius,
    this.indicatorBorderRadius,
    this.indicatorShadow,
    this.showIndicator = true,
    this.indicatorSize,
  });

  // Constructor với style mặc định cho listening practice
  const CustomTabBar.listening({
    super.key,
    required this.tabController,
    this.onTabChanged,
    this.margin = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    this.padding = const EdgeInsets.all(4),
    this.backgroundColor = AppColors.backgroundSecondary,
    this.indicatorColor = Colors.white,
    this.labelColor = AppColors.textPrimary,
    this.unselectedLabelColor = AppColors.textSecondary,
    this.labelStyle,
    this.unselectedLabelStyle,
    this.borderRadius = 12,
    this.indicatorBorderRadius = 6,
    this.indicatorShadow,
    this.showIndicator = true,
    this.indicatorSize = TabBarIndicatorSize.tab,
  }) : tabLabels = const ['Listen and Type', 'Listen and Read'];

  // Constructor với style đơn giản
  const CustomTabBar.simple({
    super.key,
    required this.tabController,
    required this.tabLabels,
    this.onTabChanged,
    this.margin = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    this.padding = const EdgeInsets.all(8),
    this.backgroundColor = Colors.transparent,
    this.indicatorColor = AppColors.blueLight,
    this.labelColor = AppColors.textPrimary,
    this.unselectedLabelColor = AppColors.textSecondary,
    this.labelStyle,
    this.unselectedLabelStyle,
    this.borderRadius = 8,
    this.indicatorBorderRadius = 4,
    this.indicatorShadow,
    this.showIndicator = true,
    this.indicatorSize = TabBarIndicatorSize.tab,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius ?? 8),
      ),
      padding: padding,
      child: TabBar(
        controller: tabController,
        onTap: onTabChanged,
        indicator:
            showIndicator
                ? BoxDecoration(
                  color: indicatorColor ?? Colors.white,
                  borderRadius: BorderRadius.circular(
                    indicatorBorderRadius ?? 6,
                  ),
                  boxShadow:
                      indicatorShadow ??
                      [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 2,
                          offset: const Offset(0, 2),
                        ),
                      ],
                )
                : const BoxDecoration(),
        indicatorSize: indicatorSize ?? TabBarIndicatorSize.tab,
        labelColor: labelColor ?? AppColors.textPrimary,
        unselectedLabelColor: unselectedLabelColor ?? AppColors.textSecondary,
        labelStyle:
            labelStyle ??
            AppStyle.bodyMedium.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: unselectedLabelStyle ?? AppStyle.bodyMedium,
        dividerColor: Colors.transparent,
        tabs: tabLabels.map((label) => Tab(text: label)).toList(),
      ),
    );
  }
}

// Widget wrapper để dễ sử dụng cho các trường hợp cụ thể
class ListeningSegmentedControl extends StatelessWidget {
  final TabController tabController;
  final ValueChanged<int>? onTabChanged;

  const ListeningSegmentedControl({
    super.key,
    required this.tabController,
    this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    return CustomTabBar.listening(
      tabController: tabController,
      onTabChanged: onTabChanged,
    );
  }
}
