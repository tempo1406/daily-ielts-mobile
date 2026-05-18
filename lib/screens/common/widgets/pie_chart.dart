import 'dart:math';
import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class PieChart extends StatefulWidget {
  final double progress;
  final Color backgroundColor;
  final LinearGradient progressColor;
  final double size;
  final double strokeWidth;
  final bool? showCenterText;
  final TextStyle? centerTextStyle;
  final Color? valueTextColor;
  final Color? fillColor;

  const PieChart({
    super.key,
    this.progress = 0.0,
    this.backgroundColor = AppColors.border,
    this.progressColor = AppColors.gradientPrimary,
    this.size = 40.0,
    this.strokeWidth = 3.0,
    this.showCenterText = false,
    this.centerTextStyle,
    this.valueTextColor,
    this.fillColor,
  });

  @override
  State<PieChart> createState() => _PieChartState();
}

class _PieChartState extends State<PieChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _animation = Tween<double>(begin: 0.0, end: widget.progress).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    _animationController.forward();
  }

  @override
  void didUpdateWidget(PieChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress) {
      _animation = Tween<double>(
        begin: oldWidget.progress,
        end: widget.progress,
      ).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Curves.easeOutCubic,
        ),
      );
      _animationController
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            return CustomPaint(
              painter: _PieChartPainter(
                progress: _animation.value,
                strokeWidth: widget.strokeWidth,
                gradient: widget.progressColor,
                backgroundColor: widget.backgroundColor,
                fillColor: widget.fillColor ?? Colors.transparent,
              ),
              child: SizedBox(
                width: widget.size,
                height: widget.size,
                child: Center(
                  child: Text(
                    widget.showCenterText == true
                        ? '${(_animation.value * 100).toStringAsFixed(0)}%'
                        : '',
                    style:
                        widget.centerTextStyle ??
                        AppStyle.headingSmall.copyWith(
                          color: widget.valueTextColor ?? AppColors.textPrimary,
                          fontSize: widget.size * 0.28,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _PieChartPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final LinearGradient gradient;
  final Color backgroundColor;
  final Color fillColor;

  _PieChartPainter({
    required this.progress,
    required this.strokeWidth,
    required this.gradient,
    required this.backgroundColor,
    required this.fillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Vẽ fill bên trong
    if (fillColor != Colors.transparent) {
      final fillPaint = Paint()..color = fillColor;
      canvas.drawCircle(center, radius, fillPaint);
    }

    // Vẽ nền xám mờ
    final backgroundPaint =
        Paint()
          ..color = backgroundColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, backgroundPaint);

    // Gradient quanh vòng tròn
    final gradientShader = SweepGradient(
      startAngle: -pi / 2,
      endAngle: 1.5 * pi,
      colors: gradient.colors,
      transform: GradientRotation(-pi / 2),
    ).createShader(rect);

    final progressPaint =
        Paint()
          ..shader = gradientShader
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = strokeWidth;

    canvas.drawArc(rect, -pi / 2, 2 * pi * progress, false, progressPaint);
  }

  @override
  bool shouldRepaint(covariant _PieChartPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.gradient != gradient ||
      oldDelegate.backgroundColor != backgroundColor ||
      oldDelegate.fillColor != fillColor;
}
