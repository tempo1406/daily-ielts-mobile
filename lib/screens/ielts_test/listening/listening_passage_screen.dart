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
import 'package:ielts_learning/screens/ielts_test/listening/widgets/section_audio_player.dart';
import 'package:ielts_learning/screens/ielts_test/listening/listening_result_screen.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/models/ielts_test_detail_model.dart';

class ListeningPassageData {
  final String testId;

  ListeningPassageData({required this.testId});
}

class ListeningPassageScreen extends StatefulWidget {
  final ListeningPassageData passageData;

  const ListeningPassageScreen({super.key, required this.passageData});

  @override
  State<ListeningPassageScreen> createState() => _ListeningPassageScreenState();
}

class _ListeningPassageScreenState extends State<ListeningPassageScreen> {
  // Study time tracking
  late final StudyTimeTrackerService _tracker;

  @override
  void initState() {
    super.initState();
    // Start tracking study time
    _tracker = GetIt.instance<StudyTimeTrackerService>();
    _tracker.startSession(SkillType.listening);
  }

  @override
  void deactivate() {
    // Save study time when widget is being deactivated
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
        StudyTimeEvent.addStudyTime(
          skill: SkillType.listening,
          minutes: minutes,
        ),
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
                      AppRouter.listeningIeltsResult.name,
                      extra: ListeningResultData(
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
                                  IeltsTestType.listening,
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

          // Header content - Audio player with improved URL retrieval
          headerContent: (context, section) {
            // Get all questions for this section and find the first with audio
            final sectionQuestions =
                testDetail.questions
                    .where((q) => q.section == section)
                    .toList();

            String? audioUrl;
            // Try to find audio URL from any question in this section
            for (final question in sectionQuestions) {
              if (question.content.audio_src.isNotEmpty) {
                audioUrl = question.content.audio_src;
                break; // Use the first valid audio URL found
              }
            }

            return SectionAudioPlayer(
              key: ValueKey('audio-section-$section'),
              section: section,
              audioUrl: audioUrl,
              testDuration: testDetail.duration,
            );
          },

          // Question content builder using BLoC state directly
          contentBuilder: (context, question, questionIndex, globalIndex) {
            return QuestionContent(
              question: question,
              questionNumber: globalIndex + 1,
              userAnswer: _getUserAnswer(state, question.id),
              onAnswerChanged: (answer) {
                // Use question.id for proper mapping but BLoC expects index for now
                // We'll need to find the question by ID in the BLoC
                context.read<IeltsBloc>().add(
                  IeltsEvent.updateAnswer(globalIndex, answer),
                );
              },
            );
          },

          // Custom colors for listening theme
          activeBackgroundColor: AppColors.blueLight,
          inactiveBackgroundColor: AppColors.border,
          activeBorderColor: AppColors.blueLight,
          inactiveBorderColor: Colors.grey[200],
          activeTextColor: Colors.white,
          activeProgressColor: Colors.white,
          inactiveProgressColor: AppColors.blueLight,
          activeProgressBackgroundColor: Colors.white.withOpacity(0.3),
          inactiveProgressBackgroundColor: Colors.grey[200],
          showGlobalOrder: true,
        );
      },
    );
  }
}
