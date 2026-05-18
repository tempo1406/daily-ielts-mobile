import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class NavBarItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const NavBarItem({
    super.key,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<NavBarItem> createState() => _NavBarItemState();
}

class _NavBarItemState extends State<NavBarItem> {
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          splashColor: AppColors.primary.withOpacity(0.2),
          highlightColor: AppColors.primary.withOpacity(0.1),
          onTap: widget.onTap,
          child: SizedBox(
            height: 64,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Hiện thị icon và label khi select
                AnimatedAlign(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  alignment:
                      widget.isSelected
                          ? const Alignment(0, -0.4)
                          : Alignment.center,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    child: Icon(
                      widget.icon,
                      size: widget.isSelected ? 24 : 22,
                      color:
                          widget.isSelected
                              ? AppColors.primary
                              : AppColors.textSecondary,
                    ),
                  ),
                ),

                /// LABEL (Chỉ hiện khi select)
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 250),
                  bottom: widget.isSelected ? 4 : -16, // trượt lên khi hiện
                  left: 0,
                  right: 0,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 250),
                    opacity: widget.isSelected ? 1.0 : 0.0,
                    child: Text(
                      widget.label,
                      textAlign: TextAlign.center,
                      style: AppStyle.bodySmall.copyWith(
                        color: AppColors.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
