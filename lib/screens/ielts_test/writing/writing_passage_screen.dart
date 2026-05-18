import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:ielts_learning/helpers/enums/app_router.dart';
import 'package:ielts_learning/models/enums/ielts_test_type.dart';
import 'package:ielts_learning/models/ielts_test_detail_model.dart';
import 'package:ielts_learning/models/study_time_model.dart';
import 'package:ielts_learning/core/services/study_time_tracker_service.dart';
import 'package:ielts_learning/screens/progress/bloc/study_time_bloc.dart';
import 'package:ielts_learning/screens/ielts_test/bloc/ielts_bloc.dart';
import 'package:ielts_learning/screens/ielts_test/common/layouts/passage_exam_layout.dart';
import 'package:ielts_learning/screens/ielts_test/writing/widgets/writing_answer_question.dart';
import 'package:ielts_learning/screens/ielts_test/writing/writing_result_screen.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class WritingPassageData {
  final String testId;
  WritingPassageData({required this.testId});
}

class WritingPassageScreen extends StatefulWidget {
  final WritingPassageData passageData;
  const WritingPassageScreen({super.key, required this.passageData});

  @override
  State<WritingPassageScreen> createState() => _WritingPassageScreenState();
}

class _WritingPassageScreenState extends State<WritingPassageScreen> {
  // Study time tracking
  late final StudyTimeTrackerService _tracker;

  @override
  void initState() {
    super.initState();
    // Start tracking study time
    _tracker = GetIt.instance<StudyTimeTrackerService>();
    _tracker.startSession(SkillType.writing);
  }

  @override
  void deactivate() {
    _saveStudyTime();
    super.deactivate();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _saveStudyTime() {
    final minutes = _tracker.endSession();
    if (minutes > 0 && mounted) {
      context.read<StudyTimeBloc>().add(
        StudyTimeEvent.addStudyTime(skill: SkillType.writing, minutes: minutes),
      );
    }
  }

  void _submitTest(BuildContext context, IeltsState state) {
    final questions = state.examIeltsCurrentDetail?.questions ?? [];
    final answeredCount = state.userAnswers.length;

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: AppColors.background,
            title: const Text('Submit Test'),
            content: Text(
              'Are you sure you want to submit your test?\n'
              'You have answered $answeredCount out of ${questions.length} questions.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              BlocConsumer<IeltsBloc, IeltsState>(
                listener: (context, state) {
                  if (state.isTestSubmitted && state.submissionDetail != null) {
                    Navigator.pop(context);

                    context.pushReplacementNamed(
                      AppRouter.writingIeltsResult.name,
                      extra: WritingResultData(
                        questions: questions,
                        userAnswers: state.userAnswers,
                        testTitle: state.examIeltsCurrentDetail?.title ?? '',
                        submissionDetail: state.submissionDetail!,
                      ),
                    );
                  }
                  if (state.failure != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(state.failure!.message)),
                    );
                  }
                },
                builder: (context, state) {
                  return ElevatedButton(
                    onPressed:
                        state.isTestSubmitting
                            ? null
                            : () {
                              context.read<IeltsBloc>().add(
                                IeltsEvent.submitTest(
                                  state.examIeltsCurrentDetail!.id,
                                  IeltsTestType.writing,
                                  state.userAnswers,
                                ),
                              );
                            },
                    child:
                        state.isTestSubmitting
                            ? const SizedBox(
                              height: 16,
                              width: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                            : const Text('Submit'),
                  );
                },
              ),
            ],
          ),
    );
  }

  String _getUserAnswer(IeltsState state, String questionId) {
    final userAnswer = state.userAnswers.firstWhere(
      (answer) => answer.questionId == questionId,
      orElse: () => const UserAnswer(questionId: '', answer: ''),
    );
    return userAnswer.answer;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<IeltsBloc, IeltsState>(
      listener: (context, state) {
        if (state.failure != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.failure!.message)));
        }
      },
      builder: (context, state) {
        return PassageExamLayout(
          questions: state.examIeltsCurrentDetail?.questions ?? [],
          userAnswers: state.userAnswers,
          testTitle: state.examIeltsCurrentDetail?.title ?? '',
          testDuration: state.examIeltsCurrentDetail?.duration ?? 0,
          currentQuestionIndex: state.currentQuestionIndex,
          currentSection: state.currentSection,
          onQuestionTap:
              (index) =>
                  context.read<IeltsBloc>().add(IeltsEvent.goToQuestion(index)),
          onSectionChanged:
              (section) => context.read<IeltsBloc>().add(
                IeltsEvent.goToSection(section),
              ),
          onPrevious:
              () => context.read<IeltsBloc>().add(
                IeltsEvent.goToQuestion(state.currentQuestionIndex - 1),
              ),
          onNext:
              () => context.read<IeltsBloc>().add(
                IeltsEvent.goToQuestion(state.currentQuestionIndex + 1),
              ),
          onSubmit: () => _submitTest(context, state),
          contentBuilder: (context, question, questionIndex, globalIndex) {
            return WritingAnswerQuestion(
              question: question,
              questionNumber: globalIndex + 1,
              userAnswer: _getUserAnswer(state, question.id),
              onAnswerChanged: (answer) {
                context.read<IeltsBloc>().add(
                  IeltsEvent.updateAnswer(globalIndex, answer),
                );
              },
            );
          },

          activeBackgroundColor: AppColors.orangeLight,
          inactiveBackgroundColor: AppColors.border,
          activeBorderColor: AppColors.orangeLight,
          inactiveBorderColor: Colors.grey[200],
          activeTextColor: Colors.white,
          activeProgressColor: Colors.white,
          inactiveProgressColor: AppColors.orangeLight,
          activeProgressBackgroundColor: Colors.white.withOpacity(0.3),
          inactiveProgressBackgroundColor: Colors.grey[200],
          showGlobalOrder: true,
        );
      },
    );
  }
}
