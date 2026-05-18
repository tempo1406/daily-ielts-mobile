import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ielts_learning/helpers/enums/app_router.dart';
import 'package:ielts_learning/models/enums/ielts_test_type.dart';
import 'package:ielts_learning/models/ielts_exam_model.dart';
import 'package:ielts_learning/screens/common/widgets/loading.dart';
import 'package:ielts_learning/screens/ielts_test/bloc/ielts_bloc.dart';
import 'package:ielts_learning/screens/ielts_test/common/layouts/passage_preview_layout.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class WritingPreviewData {
  final ExamIelts examIelts;

  WritingPreviewData({required this.examIelts});
}

class WritingPreviewScreen extends StatefulWidget {
  final WritingPreviewData writingPreviewData;

  const WritingPreviewScreen({super.key, required this.writingPreviewData});

  @override
  State<WritingPreviewScreen> createState() => _WritingPreviewScreenState();
}

class _WritingPreviewScreenState extends State<WritingPreviewScreen> {
  @override
  void initState() {
    super.initState();
    context.read<IeltsBloc>().add(
      IeltsEvent.getCurrentIeltsExamDetailByIdAndType(
        widget.writingPreviewData.examIelts.id,
        IeltsTestType.writing,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final passageData = PassagePreviewData(
      examIelts: widget.writingPreviewData.examIelts,
      appBarName: 'Writing Test',
      iconCard: Icons.edit,
      buttonText: 'Start Writing Test',
      onStartTest: () {
        context.pushNamed(
          AppRouter.writingIeltsPassage.name,
          pathParameters: {'testId': widget.writingPreviewData.examIelts.id},
        );
      },
      instructions: [
        'Task 1: Write at least 150 words (20 minutes)',
        'Task 2: Write at least 250 words (40 minutes)',
        'Answer both tasks completely',
        'Write in a formal academic style',
        'Plan your essay before writing',
        'Check grammar, spelling, and punctuation',
        'Stay on topic and answer the question directly',
      ],
      backGround: LinearGradient(
        colors: [AppColors.orangeLight.withOpacity(0.1), Colors.white],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
      iconColor: AppColors.orangeLight,
      backgroundIcon: AppColors.orangeLight.withOpacity(0.2),
      appBarBackgroundColor: AppColors.orangeLight,
      appBarForegroundColor: AppColors.black,
      appBarTitleColor: AppColors.black,
      buttonBackgroundColor: AppColors.orangeLight,
      buttonTextColor: Colors.white,
      instructionButtonColor: AppColors.orangeLight,
    );

    return BlocConsumer<IeltsBloc, IeltsState>(
      listener: (context, state) {
        if (state.failure != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.failure!.message)));
        }
      },
      builder: (context, state) {
        return Stack(
          children: [
            // Main content
            PassagePreviewLayout(passageData: passageData),

            // Loading overlay
            if (state.isLoading) const LoadingOverlay(),
          ],
        );
      },
    );
  }
}
