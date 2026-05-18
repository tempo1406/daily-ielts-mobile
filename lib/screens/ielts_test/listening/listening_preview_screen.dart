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

class ListeningPreviewData {
  final ExamIelts examIelts;

  ListeningPreviewData({required this.examIelts});
}

class ListeningPreviewScreen extends StatefulWidget {
  final ListeningPreviewData listeningPreviewData;

  const ListeningPreviewScreen({super.key, required this.listeningPreviewData});

  @override
  State<ListeningPreviewScreen> createState() => _ListeningPreviewScreenState();
}

class _ListeningPreviewScreenState extends State<ListeningPreviewScreen> {
  @override
  void initState() {
    super.initState();
    context.read<IeltsBloc>().add(
      IeltsEvent.getCurrentIeltsExamDetailByIdAndType(
        widget.listeningPreviewData.examIelts.id,
        IeltsTestType.listening,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final passageData = PassagePreviewData(
      examIelts: widget.listeningPreviewData.examIelts,
      appBarName: 'Listening Test',
      iconCard: Icons.headset,
      buttonText: 'Start Listening Test',
      onStartTest: () {
        context.pushNamed(
          AppRouter.listeningIeltsPassage.name,
          pathParameters: {'testId': widget.listeningPreviewData.examIelts.id},
        );
      },
      instructions: [
        'You will hear recordings only ONCE',
        'Answer all questions in order',
        'Write your answers as you listen',
        'Transfer answers to answer sheet at the end',
        'Check spelling and grammar carefully',
        'Follow word limits for each question type',
      ],
      backGround: LinearGradient(
        colors: [AppColors.blueLight.withOpacity(0.1), Colors.white],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
      iconColor: AppColors.blueLight,
      backgroundIcon: AppColors.blueLight.withOpacity(0.2),
      appBarBackgroundColor: AppColors.blueLight,
      appBarForegroundColor: AppColors.black,
      appBarTitleColor: AppColors.black,
      buttonBackgroundColor: AppColors.blueLight,
      buttonTextColor: Colors.white,
      instructionButtonColor: AppColors.blueLight,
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
