import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class DualValueText extends StatelessWidget {
  final String mainValue;
  final String subValue;
  final TextStyle? mainStyle;
  final TextStyle? subStyle;
  final TextAlign textAlign;
  final double spacing;

  const DualValueText({
    super.key,
    required this.mainValue,
    required this.subValue,
    this.mainStyle,
    this.subStyle,
    this.textAlign = TextAlign.start,
    this.spacing = 0,
  });

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: textAlign,
      text: TextSpan(
        children: [
          TextSpan(text: mainValue, style: mainStyle ?? AppStyle.headingMedium),
          if (spacing > 0) WidgetSpan(child: SizedBox(width: spacing)),
          TextSpan(text: subValue, style: subStyle ?? AppStyle.bodySmall),
        ],
      ),
    );
  }
}
