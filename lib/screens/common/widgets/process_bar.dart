import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class ProcessBar extends StatefulWidget {
  final double progress;
  final Color backgroundColor;
  final LinearGradient progressColor;
  final Color progressVaueColor;
  final double height;
  final bool showValue;
  final TextStyle? valueTextStyle;
  final Duration animationDuration;

  const ProcessBar({
    super.key,
    required this.progress,
    this.backgroundColor = AppColors.border,
    this.progressColor = AppColors.gradientPrimary,
    this.progressVaueColor = AppColors.background,
    this.height = 8.0,
    this.showValue = false,
    this.valueTextStyle,
    this.animationDuration = const Duration(milliseconds: 800),
  });

  @override
  State<ProcessBar> createState() => _ProcessBarState();
}

class _ProcessBarState extends State<ProcessBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _progressAnimation;
  late Animation<double> _valueAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );

    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: widget.progress,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    _valueAnimation = Tween<double>(begin: 0.0, end: widget.progress).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    _animationController.forward();
  }

  @override
  void didUpdateWidget(ProcessBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress) {
      _progressAnimation = Tween<double>(
        begin: _progressAnimation.value,
        end: widget.progress,
      ).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Curves.easeOutCubic,
        ),
      );

      _valueAnimation = Tween<double>(
        begin: _valueAnimation.value,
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

    if (oldWidget.animationDuration != widget.animationDuration) {
      _animationController.duration = widget.animationDuration;
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Container(
                height: widget.height,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(widget.height / 2),
                  color: widget.backgroundColor,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(widget.height / 2),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: _progressAnimation.value.clamp(0.0, 1.0),
                    child: Container(
                      decoration: BoxDecoration(gradient: widget.progressColor),
                    ),
                  ),
                ),
              ),
            ),
            if (widget.showValue) ...[
              const SizedBox(width: 12),
              AnimatedOpacity(
                opacity: _animationController.value > 0.3 ? 1.0 : 0.0,
                duration: Duration(milliseconds: 200),
                child: Text(
                  '${(_valueAnimation.value * 100).toStringAsFixed(0)}%',
                  style:
                      widget.valueTextStyle ??
                      AppStyle.bodyLarge.copyWith(
                        color: AppColors.primaryLight,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
