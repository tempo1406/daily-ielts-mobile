import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class BarChartData {
  final String label;
  final double value;
  final Color? color;
  final bool isHighlighted;

  const BarChartData({
    required this.label,
    required this.value,
    this.color,
    this.isHighlighted = false,
  });
}

class BarChart extends StatefulWidget {
  final List<BarChartData> data;
  final double maxHeight;
  final double barWidth;
  final double spacing;
  final bool showValues;
  final bool showLabels;
  final Color defaultBarColor;
  final Duration animationDuration;
  final bool animate;

  const BarChart({
    super.key,
    required this.data,
    this.maxHeight = 120.0,
    this.barWidth = 24.0,
    this.spacing = 12.0,
    this.showValues = true,
    this.showLabels = true,
    this.defaultBarColor = AppColors.primary,
    this.animationDuration = const Duration(milliseconds: 1200),
    this.animate = true,
  });

  @override
  State<BarChart> createState() => _BarChartState();
}

class _BarChartState extends State<BarChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();

    if (widget.animate) {
      _animationController = AnimationController(
        duration: widget.animationDuration,
        vsync: this,
      );

      _setupAnimations();
      _animationController.forward();
    }
  }

  void _setupAnimations() {
    _animations = [];
    final maxValue =
        widget.data.isEmpty
            ? 1.0
            : widget.data.map((e) => e.value).reduce((a, b) => a > b ? a : b);

    for (int i = 0; i < widget.data.length; i++) {
      final delay = i * 0.1;
      final animation = Tween<double>(
        begin: 0.0,
        end: widget.data[i].value / maxValue,
      ).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(
            delay,
            (delay + 0.6).clamp(0.0, 1.0),
            curve: Curves.elasticOut,
          ),
        ),
      );
      _animations.add(animation);
    }
  }

  @override
  void dispose() {
    if (widget.animate) {
      _animationController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty) {
      return const SizedBox();
    }

    final maxValue = widget.data
        .map((e) => e.value)
        .reduce((a, b) => a > b ? a : b);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Chart and Labels combined
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: widget.data.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: SizedBox(
                        height: widget.maxHeight + (widget.showValues ? 35 : 0), // Giảm từ 40 xuống 35
                        child: _buildBar(item, index, maxValue),
                      ),
                    ),
                
                if (widget.showLabels) ...[
                  const SizedBox(height: 12),
                  _buildLabel(item),
                ],
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildBar(BarChartData item, int index, double maxValue) {
    final normalizedHeight = (item.value / maxValue) * widget.maxHeight;
    final barColor = item.color ?? widget.defaultBarColor;

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Value text
        if (widget.showValues) ...[
          SizedBox(
            height: 12,
            child: AnimatedBuilder(
              animation:
                  widget.animate
                      ? _animations[index]
                      : const AlwaysStoppedAnimation(1.0),
              builder: (context, child) {
                final animatedValue =
                    widget.animate
                        ? item.value * _animations[index].value
                        : item.value;

                return FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _formatValue(animatedValue),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color:
                          item.isHighlighted
                              ? barColor
                              : AppColors.textSecondary,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 1),
        ],

        // Bar
        Flexible(
          child: AnimatedBuilder(
            animation:
                widget.animate
                    ? _animations[index]
                    : const AlwaysStoppedAnimation(1.0),
            builder: (context, child) {
              final animatedHeight =
                  widget.animate
                      ? normalizedHeight * _animations[index].value
                      : normalizedHeight;

              return Container(
                width: widget.barWidth,
                height: animatedHeight,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(widget.barWidth / 4),
                  gradient:
                      item.isHighlighted
                          ? LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [barColor, barColor.withOpacity(0.7)],
                          )
                          : null,
                  color: item.isHighlighted ? null : barColor.withOpacity(0.8),
                  boxShadow:
                      item.isHighlighted
                          ? [
                            BoxShadow(
                              color: barColor.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ]
                          : null,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildLabel(BarChartData item) {
    return SizedBox(
      width: 60,
      height: 18,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          item.label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            fontWeight: item.isHighlighted ? FontWeight.w600 : FontWeight.w500,
            color:
                item.isHighlighted
                    ? (item.color ?? widget.defaultBarColor)
                    : AppColors.textSecondary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  String _formatValue(double value) {
    if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}k';
    }
    return value.toInt().toString();
  }
}

// Specialized ranking bar chart
class RankingBarChart extends StatelessWidget {
  final List<RankingBarData> rankings;
  final String? currentUserId;

  const RankingBarChart({
    super.key,
    required this.rankings,
    this.currentUserId,
  });

  @override
  Widget build(BuildContext context) {
    final chartData =
        rankings.map((ranking) {
          Color barColor;

          // Special colors for top positions
          if (ranking.rank == 1) {
            barColor = const Color(0xFFFFD700);
          } else if (ranking.rank == 2) {
            barColor = const Color(0xFFC0C0C0);
          } else if (ranking.rank == 3) {
            barColor = const Color(0xFFCD7F32);
          } else {
            barColor = AppColors.primary;
          }

          return BarChartData(
            label: ranking.name,
            value: ranking.score.toDouble(),
            color: barColor,
            isHighlighted: ranking.userId == currentUserId,
          );
        }).toList();

    return BarChart(
      data: chartData,
      maxHeight: 80,
      barWidth: 18,
      spacing: 6,
      showValues: true,
      showLabels: true,
      animationDuration: const Duration(milliseconds: 1500),
    );
  }
}

class RankingBarData {
  final String userId;
  final String name;
  final int rank;
  final int score;

  const RankingBarData({
    required this.userId,
    required this.name,
    required this.rank,
    required this.score,
  });
}
