import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class CommonSearchBar extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final Function(String) onChanged;
  final VoidCallback? onClear;
  final EdgeInsetsGeometry? margin;
  final Color? backgroundColor;
  final Color? borderColor;
  final double borderRadius;
  final IconData? prefixIcon;
  final Color? iconColor;
  final double? height;

  const CommonSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    this.hintText = 'Search...',
    this.onClear,
    this.margin,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius = 12.0,
    this.prefixIcon = Icons.search,
    this.iconColor,
    this.height = 48.0,
  });

  @override
  State<CommonSearchBar> createState() => _CommonSearchBarState();
}

class _CommonSearchBarState extends State<CommonSearchBar> {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: widget.margin,
      height: widget.height,
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? Colors.grey[100],
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: Border.all(color: widget.borderColor ?? Colors.grey[300]!),
      ),
      child: TextField(
        controller: widget.controller,
        onChanged: (value) {
          widget.onChanged(value);
          setState(() {}); // Refresh to show/hide clear button
        },
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: TextStyle(color: AppColors.border, fontSize: 14),
          prefixIcon:
              widget.prefixIcon != null
                  ? Icon(
                    widget.prefixIcon,
                    color: widget.iconColor ?? AppColors.border,
                    size: 20,
                  )
                  : null,
          suffixIcon:
              widget.controller.text.isNotEmpty
                  ? IconButton(
                    icon: Icon(
                      Icons.clear,
                      color: widget.iconColor ?? AppColors.border,
                      size: 20,
                    ),
                    onPressed: () {
                      widget.controller.clear();
                      widget.onChanged('');
                      if (widget.onClear != null) {
                        widget.onClear!();
                      }
                      setState(() {});
                    },
                  )
                  : null,
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }
}
