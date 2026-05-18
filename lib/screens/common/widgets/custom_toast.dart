import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class CustomToast {
  static OverlayEntry? _overlayEntry;

  static void showSuccess(BuildContext context, String message) {
    _showToast(
      context,
      message,
      Icons.check_circle,
      Colors.green,
      const Duration(seconds: 3),
    );
  }

  static void showError(BuildContext context, String message) {
    _showToast(
      context,
      message,
      Icons.error,
      Colors.red,
      const Duration(seconds: 4),
    );
  }

  static void showInfo(BuildContext context, String message) {
    _showToast(
      context,
      message,
      Icons.info,
      AppColors.primary,
      const Duration(seconds: 3),
    );
  }

  static void _showToast(
    BuildContext context,
    String message,
    IconData icon,
    Color backgroundColor,
    Duration duration,
  ) {
    // Remove existing toast if any
    _hideToast();

    final overlay = Overlay.of(context);
    final overlayEntry = OverlayEntry(
      builder:
          (context) => Positioned(
            top: MediaQuery.of(context).padding.top + 20,
            left: 16,
            right: 16,
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: backgroundColor.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(icon, color: Colors.white, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        message,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _hideToast(),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
    );

    _overlayEntry = overlayEntry;
    overlay.insert(overlayEntry);

    // Auto hide after duration
    Future.delayed(duration, () {
      _hideToast();
    });
  }

  static void _hideToast() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }
}
