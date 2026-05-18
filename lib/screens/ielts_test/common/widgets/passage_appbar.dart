import 'package:flutter/material.dart';
import 'package:ielts_learning/screens/ielts_test/common/widgets/timer_widget.dart';

class PassageAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final int duration; // Duration in minutes
  final VoidCallback? onSubmit;
  final VoidCallback? onTimeUp;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? elevation;
  final List<Widget>? additionalActions;
  final bool showSubmitButton;
  final String submitButtonText;
  final Color? submitButtonColor;
  final bool showTimer;

  const PassageAppBar({
    super.key,
    required this.title,
    required this.duration,
    this.onSubmit,
    this.onTimeUp,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation,
    this.additionalActions,
    this.showSubmitButton = true,
    this.submitButtonText = 'Submit',
    this.submitButtonColor,
    this.showTimer = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: backgroundColor ?? Colors.white,
      foregroundColor: foregroundColor ?? Colors.black87,
      elevation: elevation ?? 1,
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
      ),
      actions: [
        // Timer Widget
        if (showTimer) ...[
          TimerWidget(duration: duration, onTimeUp: onTimeUp ?? () {}),
          const SizedBox(width: 8),
        ],

        // Additional Actions
        if (additionalActions != null) ...additionalActions!,

        // Submit Button
        if (showSubmitButton && onSubmit != null) ...[
          TextButton(
            onPressed: onSubmit,
            child: Text(
              submitButtonText,
              style: TextStyle(
                color: submitButtonColor ?? Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ],
    );
  }
}
