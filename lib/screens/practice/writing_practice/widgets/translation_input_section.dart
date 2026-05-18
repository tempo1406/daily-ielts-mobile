import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class TranslationInputSection extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onHintTap;
  final VoidCallback onSubmit;
  final int credits;
  final bool isSubmitting;

  const TranslationInputSection({
    super.key,
    required this.controller,
    required this.onHintTap,
    required this.onSubmit,
    required this.credits,
    this.isSubmitting = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        _SectionHeader(),
        const SizedBox(height: 12),

        // Input field
        _TranslationTextField(controller: controller, enabled: !isSubmitting),
        const SizedBox(height: 16),

        // Action buttons row
        Row(
          children: [
            // Hint button
            Expanded(
              child: _HintButton(onTap: onHintTap, enabled: !isSubmitting),
            ),
            const SizedBox(width: 12),
            // Submit button
            Expanded(
              flex: 2,
              child: _SubmitButton(onTap: onSubmit, isSubmitting: isSubmitting),
            ),
          ],
        ),
      ],
    );
  }
}

/// Section Header - Icon and title for translation input
class _SectionHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            gradient: AppColors.gradientOrangeLight,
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

/// Translation Text Field - Multi-line input field with modern design
class _TranslationTextField extends StatelessWidget {
  final TextEditingController controller;
  final bool enabled;

  const _TranslationTextField({required this.controller, this.enabled = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: enabled ? Colors.white : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border.withOpacity(0.3)),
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
        enabled: enabled,
        maxLines: 5,
        style: AppStyle.bodyMedium.copyWith(
          color: enabled ? AppColors.textPrimary : AppColors.textSecondary,
          height: 1.6,
        ),
        decoration: InputDecoration(
          hintText:
              'Type your English translation here...\n(Only translate the highlighted sentence)',
          hintStyle: AppStyle.bodyMedium.copyWith(
            color: AppColors.textSecondary.withOpacity(0.6),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.all(16),
          filled: true,
          fillColor: enabled ? Colors.white : Colors.grey.shade100,
        ),
      ),
    );
  }
}

/// Hint Button - Outlined button to show hints
class _HintButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool enabled;

  const _HintButton({required this.onTap, this.enabled = true});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: enabled ? onTap : null,
      icon: Icon(
        Icons.lightbulb_outline_rounded,
        size: 20,
        color: enabled ? AppColors.warning : AppColors.textSecondary,
      ),
      label: Text(
        'Get Hint',
        style: AppStyle.bodyMedium.copyWith(
          color: enabled ? AppColors.warning : AppColors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        side: BorderSide(
          color:
              enabled
                  ? AppColors.warning.withOpacity(0.5)
                  : AppColors.border.withOpacity(0.3),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

/// Submit Button - Elevated button with credit badge
class _SubmitButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool isSubmitting;

  const _SubmitButton({required this.onTap, this.isSubmitting = false});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: isSubmitting ? null : onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.orange,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        elevation: 2,
        shadowColor: AppColors.orange.withOpacity(0.3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        disabledBackgroundColor: AppColors.orange.withOpacity(0.6),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isSubmitting)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          else
            const Icon(Icons.send_rounded, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          Text(
            isSubmitting ? 'Submitting...' : 'Submit Answer',
            style: AppStyle.bodyMedium.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (!isSubmitting) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Text('💰', style: TextStyle(fontSize: 12)),
                  const SizedBox(width: 2),
                  Text(
                    '1',
                    style: AppStyle.bodySmall.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
