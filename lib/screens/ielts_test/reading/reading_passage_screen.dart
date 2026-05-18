import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:ielts_learning/helpers/enums/app_router.dart';
import 'package:ielts_learning/models/enums/ielts_test_type.dart';
import 'package:ielts_learning/models/study_time_model.dart';
import 'package:ielts_learning/core/services/study_time_tracker_service.dart';
import 'package:ielts_learning/screens/progress/bloc/study_time_bloc.dart';
import 'package:ielts_learning/screens/common/widgets/loading.dart';
import 'package:ielts_learning/screens/ielts_test/bloc/ielts_bloc.dart';
import 'package:ielts_learning/screens/ielts_test/common/layouts/passage_exam_layout.dart';
import 'package:ielts_learning/screens/ielts_test/common/widgets/question_types/question_content.dart';
import 'package:ielts_learning/screens/ielts_test/reading/reading_result_screen.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/models/ielts_test_detail_model.dart';

class ReadingPassageData {
  final String testId;

  ReadingPassageData({required this.testId});
}

class ReadingPassageScreen extends StatefulWidget {
  final ReadingPassageData passageData;

  const ReadingPassageScreen({super.key, required this.passageData});

  @override
  State<ReadingPassageScreen> createState() => _ReadingPassageScreenState();
}

class _ReadingPassageScreenState extends State<ReadingPassageScreen> {
  // Study time tracking
  late final StudyTimeTrackerService _tracker;

  @override
  void initState() {
    super.initState();
    // Start tracking study time
    _tracker = GetIt.instance<StudyTimeTrackerService>();
    _tracker.startSession(SkillType.reading);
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
        StudyTimeEvent.addStudyTime(skill: SkillType.reading, minutes: minutes),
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
                      AppRouter.readingIeltsResult.name,
                      extra: ReadingResultData(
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
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.red,
                      foregroundColor: Colors.white,
                    ),
                    onPressed:
                        state.isTestSubmitting
                            ? null
                            : () {
                              context.read<IeltsBloc>().add(
                                IeltsEvent.submitTest(
                                  state.examIeltsCurrentDetail!.id,
                                  IeltsTestType.reading,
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
        // Show loading if no data available
        if (state.examIeltsCurrentDetail == null) {
          return const Scaffold(body: Center(child: Loading()));
        }

        final testDetail = state.examIeltsCurrentDetail!;

        return PassageExamLayout(
          questions: testDetail.questions,
          userAnswers: state.userAnswers,
          testTitle: testDetail.title,
          testDuration: testDetail.duration,
          currentQuestionIndex: state.currentQuestionIndex,
          currentSection: state.currentSection,
          onQuestionTap:
              (index) =>
                  context.read<IeltsBloc>().add(IeltsEvent.goToQuestion(index)),
          onSectionChanged:
              (section) => context.read<IeltsBloc>().add(
                IeltsEvent.goToSection(section),
              ),
          onPrevious: () {
            if (state.currentQuestionIndex > 0) {
              context.read<IeltsBloc>().add(
                IeltsEvent.goToQuestion(state.currentQuestionIndex - 1),
              );
            }
          },
          onNext: () {
            if (state.currentQuestionIndex < testDetail.questions.length - 1) {
              context.read<IeltsBloc>().add(
                IeltsEvent.goToQuestion(state.currentQuestionIndex + 1),
              );
            }
          },
          onSubmit: () => _submitTest(context, state),

          // No header content for reading (no audio player)
          headerContent: null,

          // Question content builder using BLoC state directly
          contentBuilder: (context, question, questionIndex, globalIndex) {
            return QuestionContent(
              question: question,
              questionNumber: globalIndex + 1,
              userAnswer: _getUserAnswer(state, question.id),
              allQuestions: testDetail.questions,
              currentQuestionIndex: globalIndex,
              onAnswerChanged: (answer) {
                context.read<IeltsBloc>().add(
                  IeltsEvent.updateAnswer(globalIndex, answer),
                );
              },
            );
          },

          // Custom colors for reading theme (red)
          activeBackgroundColor: AppColors.redLight,
          inactiveBackgroundColor: AppColors.border,
          activeBorderColor: AppColors.redLight,
          inactiveBorderColor: Colors.grey[200],
          activeTextColor: Colors.white,
          activeProgressColor: Colors.white,
          inactiveProgressColor: AppColors.redLight,
          activeProgressBackgroundColor: Colors.white.withOpacity(0.3),
          inactiveProgressBackgroundColor: Colors.grey[200],
          showGlobalOrder: true,
        );
      },
    );
  }
}
