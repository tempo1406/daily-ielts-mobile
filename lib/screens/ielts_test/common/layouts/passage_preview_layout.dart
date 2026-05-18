import 'package:flutter/material.dart';
import 'package:ielts_learning/models/ielts_exam_model.dart';
import 'package:ielts_learning/screens/common/widgets/icon_container.dart';
import 'package:ielts_learning/screens/ielts_test/common/widgets/custom_main_appbar.dart';
import 'package:ielts_learning/screens/ielts_test/common/widgets/test_infor_card.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class PassagePreviewData {
  final String appBarName;
  final TextStyle? appBarStyle;
  final LinearGradient? backGround;
  final IconData iconCard;
  final Color? iconColor;
  final Color? backgroundIcon;
  final ExamIelts examIelts;
  final String buttonText;
  final VoidCallback onStartTest;
  final List<String> instructions;
  final Color appBarBackgroundColor;
  final Color appBarForegroundColor;
  final Color appBarTitleColor;
  final Color buttonBackgroundColor;
  final Color buttonTextColor;
  final Color instructionButtonColor;

  PassagePreviewData({
    required this.examIelts,
    required this.appBarName,
    required this.iconCard,
    required this.buttonText,
    required this.onStartTest,
    required this.instructions,
    this.backGround,
    this.iconColor,
    this.backgroundIcon,
    this.appBarStyle,
    this.appBarBackgroundColor = AppColors.blueLight,
    this.appBarForegroundColor = AppColors.black,
    this.appBarTitleColor = AppColors.black,
    this.buttonBackgroundColor = AppColors.blueLight,
    this.buttonTextColor = Colors.white,
    this.instructionButtonColor = AppColors.blueLight,
  });
}

class PassagePreviewLayout extends StatefulWidget {
  final PassagePreviewData passageData;
  const PassagePreviewLayout({super.key, required this.passageData});

  @override
  State<PassagePreviewLayout> createState() => _PassagePreviewLayoutState();
}

class _PassagePreviewLayoutState extends State<PassagePreviewLayout> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: widget.passageData.appBarName,
        backgroundColor: widget.passageData.appBarBackgroundColor.withOpacity(
          0.2,
        ),
        foregroundColor: widget.passageData.appBarForegroundColor,
        titleColor: widget.passageData.appBarTitleColor,
      ),
      body: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient:
              widget.passageData.backGround ??
              LinearGradient(
                colors: [AppColors.blueLight.withOpacity(0.1), Colors.white],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconContainer(
              icon: widget.passageData.iconCard,
              size: 100,
              width: 150,
              height: 150,
              borderRadius: 100,
              backgroundColor:
                  widget.passageData.backgroundIcon ??
                  AppColors.blueLight.withOpacity(0.2),
              iconColor: widget.passageData.iconColor ?? Colors.blue,
            ),

            SizedBox(height: 32),

            Text(
              widget.passageData.examIelts.title,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 16),

            Text(
              widget.passageData.examIelts.description,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 48),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey[300]!,
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: TestInfoCard(
                questionCount: widget.passageData.examIelts.questions,
                duration: widget.passageData.examIelts.duration,
                sectionCount: widget.passageData.examIelts.sections,
              ),
            ),

            const SizedBox(height: 48),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: widget.passageData.onStartTest,
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.passageData.buttonBackgroundColor,
                  foregroundColor: widget.passageData.buttonTextColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 3,
                ),
                child: Text(
                  widget.passageData.buttonText,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
            ),

            const SizedBox(height: 16),

            TextButton(
              onPressed: () {
                _showInstructions(context);
              },
              child: Text(
                'View Instructions',
                style: TextStyle(
                  fontSize: 16,
                  color: widget.passageData.instructionButtonColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showInstructions(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: AppColors.background,
            title: const Text('Test Instructions'),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.passageData.instructions
                        .map((instruction) => '• $instruction')
                        .join('\n'),
                    style: TextStyle(fontSize: 14, height: 1.5),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Got it'),
              ),
            ],
          ),
    );
  }
}
