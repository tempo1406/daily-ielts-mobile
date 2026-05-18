import 'package:flutter/material.dart';
import 'package:ielts_learning/screens/ielts_test/common/widgets/custom_main_appbar.dart';
import 'package:ielts_learning/screens/practice/common/widgets/practice_level_card.dart';
import 'package:ielts_learning/screens/practice/common/widgets/practice_section_header.dart';
import 'package:ielts_learning/screens/practice/common/widgets/practice_start_button.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import '../../../../helpers/enums/writing_practice_enum.dart';
import 'ielts_exercises_screen.dart';

class IELTSSelectionScreen extends StatefulWidget {
  const IELTSSelectionScreen({super.key});

  @override
  State<IELTSSelectionScreen> createState() => _IELTSSelectionScreenState();
}

class _IELTSSelectionScreenState extends State<IELTSSelectionScreen> {
  WritingLevel? _selectedLevel;
  IELTSTask? _selectedTask;

  bool get _canStartPractice => _selectedLevel != null && _selectedTask != null;

  void _startPractice() {
    if (!_canStartPractice) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => IELTSExercisesScreen(
              level: _selectedLevel!,
              task: _selectedTask!,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'IELTS Writing',
        backgroundColor: const Color(0xFFF9B208).withOpacity(0.1),
        foregroundColor: AppColors.black,
        titleColor: AppColors.black,
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Level Selection Section
                  PracticeSectionHeader(
                    icon: Icons.trending_up_rounded,
                    title: 'Choose Your Level',
                    subtitle:
                        'Select the difficulty that matches your target band',
                    color: const Color(0xFFF9B208),
                  ),
                  const SizedBox(height: 16),
                  ...WritingLevel.values.map((level) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: PracticeLevelCard(
                        icon: level.icon,
                        title: level.displayName,
                        description: level.ieltsDescription,
                        bandScore: level.bandScore,
                        duration: level.duration,
                        isSelected: _selectedLevel == level,
                        onTap: () {
                          setState(() {
                            _selectedLevel = level;
                          });
                        },
                        accentColor: const Color(0xFFF9B208),
                      ),
                    );
                  }),
                  const SizedBox(height: 32),

                  // Task Selection Section
                  PracticeSectionHeader(
                    icon: Icons.edit_document,
                    title: 'Select Task',
                    subtitle: 'Choose between Task 1 or Task 2',
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 16),
                  ...IELTSTask.values.map((task) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: PracticeLevelCard(
                        icon: task.icon,
                        title: task.displayName,
                        description: task.description,
                        isSelected: _selectedTask == task,
                        onTap: () {
                          setState(() {
                            _selectedTask = task;
                          });
                        },
                        accentColor: AppColors.primary,
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),

          // Start Practice Button - Fixed at bottom
          PracticeStartButtonRocket(
            isEnabled: _canStartPractice,
            onPressed: _startPractice,
            text: 'Start Practice',
            backgroundColor: const Color(0xFFF9B208),
          ),
        ],
      ),
    );
  }
}
