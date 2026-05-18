import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class Loading extends StatelessWidget {
  final double size;
  final bool withBackground;
  final String? message;
  final Color? backgroundColor;

  const Loading({
    super.key,
    this.size = 200,
    this.withBackground = false,
    this.message,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final loadingWidget = Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Lottie.asset(
            'assets/animations/loading_bubbles.json',
            width: size,
            height: size,
            fit: BoxFit.contain,
          ),

          // Optional message
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );

    if (withBackground) {
      return Container(
        color: backgroundColor ?? Colors.black.withOpacity(0.3),
        child: loadingWidget,
      );
    }

    return loadingWidget;
  }
}

class LoadingOverlay extends StatelessWidget {
  final String? message;
  final double size;

  const LoadingOverlay({super.key, this.message, this.size = 200});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Loading(size: size, withBackground: true, message: message),
    );
  }
}
