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

class ReadingPreviewData {
  final ExamIelts examIelts;

  ReadingPreviewData({required this.examIelts});
}

class ReadingPreviewScreen extends StatefulWidget {
  final ReadingPreviewData readingPreviewData;

  const ReadingPreviewScreen({super.key, required this.readingPreviewData});

  @override
  State<ReadingPreviewScreen> createState() => _ReadingPreviewScreenState();
}

class _ReadingPreviewScreenState extends State<ReadingPreviewScreen> {
  @override
  void initState() {
    super.initState();
    context.read<IeltsBloc>().add(
      IeltsEvent.getCurrentIeltsExamDetailByIdAndType(
        widget.readingPreviewData.examIelts.id,
        IeltsTestType.reading,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final passageData = PassagePreviewData(
      examIelts: widget.readingPreviewData.examIelts,
      appBarName: 'Reading Test',
      iconCard: Icons.book_outlined,
      buttonText: 'Start Reading Test',
      onStartTest: () {
        context.pushNamed(
          AppRouter.readingIeltsPassage.name,
          pathParameters: {'testId': widget.readingPreviewData.examIelts.id},
        );
      },
      instructions: [
        'Read all passages carefully',
        'Answer all 40 questions within 60 minutes',
        'You can move between passages freely',
        'Manage your time wisely across 3 sections',
        'Check spelling and grammar carefully',
        'Follow word limits for each question type',
      ],
      backGround: LinearGradient(
        colors: [AppColors.redLight.withOpacity(0.1), Colors.white],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
      iconColor: AppColors.red,
      backgroundIcon: AppColors.redLight.withOpacity(0.2),
      appBarBackgroundColor: AppColors.red,
      appBarForegroundColor: Colors.white,
      appBarTitleColor: Colors.white,
      buttonBackgroundColor: AppColors.red,
      buttonTextColor: Colors.white,
      instructionButtonColor: AppColors.red,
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
