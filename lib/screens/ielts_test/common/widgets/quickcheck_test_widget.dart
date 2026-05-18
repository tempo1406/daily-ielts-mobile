import 'package:flutter/material.dart';
import 'package:ielts_learning/screens/common/widgets/icon_container.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class QuickCheckTest extends StatelessWidget {
  final String title;
  final String id;
  final IconData icon;
  final Color iconColor;
  final Color iconBackgroundColor;
  final Color buttonColor;
  final String buttonText;
  final VoidCallback? onStart;

  const QuickCheckTest({
    super.key,
    required this.title,
    required this.id,
    this.icon = Icons.check_circle_outline,
    this.iconColor = AppColors.blueLight,
    this.iconBackgroundColor = AppColors.blueLight,
    this.buttonColor = AppColors.blueLight,
    this.buttonText = 'Start',
    this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Icon and Title
          IconContainer(
            icon: icon,
            backgroundColor: iconBackgroundColor.withOpacity(0.1),
            iconColor: iconColor,
            size: 50,
            width: 100,
            height: 100,
          ),

          SizedBox(width: 20),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quick Check Test',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                Text(
                  title,
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),

                SizedBox(height: 8),

                ElevatedButton(
                  onPressed:
                      onStart ??
                      () {
                        print('Starting Quick Check Test: $id');
                      },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: buttonColor,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(buttonText),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
