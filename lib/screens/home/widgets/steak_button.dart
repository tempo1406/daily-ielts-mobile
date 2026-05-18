import 'package:flutter/material.dart';
import 'package:ielts_learning/screens/home/widgets/streak_dialog.dart';
import 'package:ielts_learning/utils/gens/assets.gen.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class SteakButton extends StatefulWidget {
  final bool canCheckIn;
  const SteakButton({super.key, this.canCheckIn = true});

  @override
  State<SteakButton> createState() => _SteakButtonState();
}

class _SteakButtonState extends State<SteakButton> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: widget.canCheckIn ? AppColors.border : AppColors.orange,
          width: 2,
        ),
      ),
      child: IconButton(
        splashColor: AppColors.orange.withValues(alpha: 0.3),
        highlightColor: AppColors.orange.withValues(alpha: 0.1),
        onPressed: () async {
          final result = await StreakDialog.show(context);

          if (result == true && mounted) {
            // User clicked "Take Quizz Now"
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Let\'s start the quiz!'),
                backgroundColor: AppColors.success,
              ),
            );
            // TODO: Navigate to quiz screen
          }
        },
        icon:
            widget.canCheckIn
                ? Assets.icons.fireUnactive.svg(width: 40, height: 40)
                : Assets.icons.fire.svg(width: 40, height: 40),
      ),
    );
  }
}
