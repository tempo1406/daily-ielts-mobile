import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';
import '../../../../helpers/constants/writing_practice_constant.dart';


class CommonTranslationInput extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback? onHintTap;
  final VoidCallback? onSubmit;
  final VoidCallback? onSkip;
  final String? placeholder;
  final Color? accentColor;
  final bool showHintButton;
  final bool showSkipButton;
  final bool showSubmitButton;
  final String? submitButtonText;
  
  // Feedback state for border color
  final bool isSubmitted;
  final bool? isCorrect;

  const CommonTranslationInput({
    super.key,
    required this.controller,
    this.onHintTap,
    this.onSubmit,
    this.onSkip,
    this.placeholder,
    this.accentColor,
    this.showHintButton = true,
    this.showSkipButton = false,
    this.showSubmitButton = true,
    this.submitButtonText,
    this.isSubmitted = false,
    this.isCorrect,
  });

  @override
  Widget build(BuildContext context) {
    final color = accentColor ?? const Color(0xFFF9B208);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        _SectionHeader(color: color),
        const SizedBox(height: 12),

        // Input field
        _TranslationTextField(
          controller: controller,
          placeholder: placeholder,
          isSubmitted: isSubmitted,
          isCorrect: isCorrect,
        ),
        const SizedBox(height: 16),

        // Action buttons row
        _ActionButtonsRow(
          onHintTap: onHintTap,
          onSubmit: onSubmit,
          onSkip: onSkip,
          showHintButton: showHintButton,
          showSkipButton: showSkipButton,
          showSubmitButton: showSubmitButton,
          submitButtonText: submitButtonText,
          accentColor: color,
        ),
      ],
    );
  }
}

/// Section Header
class _SectionHeader extends StatelessWidget {
  final Color color;

  const _SectionHeader({required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color, color.withOpacity(0.8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Icon(Icons.edit_rounded, color: Colors.white, size: 18),
        ),
        const SizedBox(width: 10),
        Text(
          'Your Translation',
          style: AppStyle.subHeadingMedium.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

/// Translation Text Field
class _TranslationTextField extends StatelessWidget {
  final TextEditingController controller;
  final String? placeholder;
  final bool isSubmitted;
  final bool? isCorrect;

  const _TranslationTextField({
    required this.controller,
    this.placeholder,
    this.isSubmitted = false,
    this.isCorrect,
  });

  @override
  Widget build(BuildContext context) {
    // Determine border color based on feedback state
    Color borderColor;
    if (isSubmitted && isCorrect != null) {
      borderColor = isCorrect! ? WritingColors.success : WritingColors.error;
    } else {
      borderColor = const Color(0xFFE5E5E5);
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        maxLines: 5,
        style: AppStyle.bodyMedium.copyWith(
          color: AppColors.textPrimary,
          height: 1.6,
        ),
        decoration: InputDecoration(
          hintText: placeholder ?? 'Enter your English translation here...',
          hintStyle: AppStyle.bodyMedium.copyWith(
            color: AppColors.textSecondary.withOpacity(0.6),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.all(16),
          filled: true,
          fillColor: const Color(0xFFF9F9F9),
        ),
      ),
    );
  }
}

/// Action Buttons Row
class _ActionButtonsRow extends StatelessWidget {
  final VoidCallback? onHintTap;
  final VoidCallback? onSubmit;
  final VoidCallback? onSkip;
  final bool showHintButton;
  final bool showSkipButton;
  final bool showSubmitButton;
  final String? submitButtonText;
  final Color accentColor;

  const _ActionButtonsRow({
    this.onHintTap,
    this.onSubmit,
    this.onSkip,
    required this.showHintButton,
    required this.showSkipButton,
    required this.showSubmitButton,
    this.submitButtonText,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Skip button 
        if (showSkipButton && onSkip != null) ...[
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onSkip,
              icon: const Icon(Icons.skip_next_rounded, size: 18),
              label: const Text('Skip'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: BorderSide(color: AppColors.blue.withOpacity(0.5)),
                foregroundColor: AppColors.blue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],

        // Hint button 
        if (showHintButton && onHintTap != null) ...[
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onHintTap,
              icon: const Icon(Icons.lightbulb_outline_rounded, size: 18),
              label: const Text('Hint'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: BorderSide(color: AppColors.warning.withOpacity(0.5)),
                foregroundColor: AppColors.warning,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],

        // Submit button 
        if (showSubmitButton && onSubmit != null)
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: onSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                elevation: 2,
                shadowColor: accentColor.withOpacity(0.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    submitButtonText ?? 'Submit',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: const [
                        Text('💰', style: TextStyle(fontSize: 12)),
                        SizedBox(width: 2),
                        Text(
                          '1',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
