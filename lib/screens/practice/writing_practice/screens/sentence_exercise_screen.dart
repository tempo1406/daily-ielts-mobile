import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:ielts_learning/models/study_time_model.dart';
import 'package:ielts_learning/core/services/study_time_tracker_service.dart';
import 'package:ielts_learning/screens/progress/bloc/study_time_bloc.dart';
import 'package:ielts_learning/core/di/injection.dart';
import 'package:ielts_learning/data/repositories/vocabulary_repository.dart';
import 'package:ielts_learning/screens/common/widgets/loading.dart';
import 'package:ielts_learning/screens/practice/common/widgets/credits_points_badges.dart';
import 'package:ielts_learning/screens/practice/common/widgets/feedback_section_widget.dart';
import 'package:ielts_learning/screens/practice/common/widgets/no_credits_dialog.dart';
import 'package:ielts_learning/screens/practice/common/widgets/quit_exercise_dialog.dart';
import 'package:ielts_learning/screens/practice/common/widgets/vietnamese_sentence_card.dart';
import 'package:ielts_learning/screens/practice/writing_practice/bloc/writing_practice_bloc.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';
import '../../../../helpers/enums/writing_practice_enum.dart';
import '../../../../models/writing_practice_model.dart';
import '../widgets/dictionary_modal.dart';
import '../widgets/draggable_dictionary_bubble.dart';
import '../widgets/hint_modal.dart';
import '../widgets/translation_input_section.dart';

class SentenceExerciseScreen extends StatefulWidget {
  final int exerciseId;
  final WritingLevel level;
  final SentenceCategory category;
  final List<WritingExerciseListItem> exercises;

  const SentenceExerciseScreen({
    super.key,
    required this.exerciseId,
    required this.level,
    required this.category,
    required this.exercises,
  });

  @override
  State<SentenceExerciseScreen> createState() => _SentenceExerciseScreenState();
}

class _SentenceExerciseScreenState extends State<SentenceExerciseScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _translationController = TextEditingController();
  int _credits = 20;
  int _points = 850;
  String _currentSentence = '';
  List<WritingVocabulary> _vocabs = [];
  List<WritingVocabulary> _currentHints = [];
  SentenceFeedback? _feedback;
  bool _isSubmitted = false;
  bool _isSubmitting = false;
  bool _hasShownHintModal = false;
  int? _lastLoadedExerciseId;
  late AnimationController _shakeController;
  final Set<int> _completedInSession = {};

  // Study time tracking
  late final StudyTimeTrackerService _tracker;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _currentHints = [];
    _hasShownHintModal = false;

    for (var exercise in widget.exercises) {
      if (exercise.status == 'completed') {
        _completedInSession.add(exercise.id);
      }
    }

    context.read<WritingPracticeBloc>().add(
      WritingPracticeEvent.getExerciseDetail(
        exerciseId: widget.exerciseId,
        forceRefresh: false,
      ),
    );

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
    _translationController.dispose();
    _shakeController.dispose();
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

  void _handleHint() {
    if (_credits <= 0) {
      _showNoCreditsDialog();
      return;
    }

    final state = context.read<WritingPracticeBloc>().state;
    if (state.currentExercise == null) return;

    final currentExerciseId = _lastLoadedExerciseId ?? widget.exerciseId;

    context.read<WritingPracticeBloc>().add(
      WritingPracticeEvent.getHints(
        exerciseId: currentExerciseId,
        segmentIndex: 0,
      ),
    );

    setState(() {
      _credits -= 1;
    });
  }

  void _handleSubmit() {
    if (_translationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your translation'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_credits <= 0) {
      _showNoCreditsDialog();
      return;
    }

    final state = context.read<WritingPracticeBloc>().state;
    if (state.currentExercise == null) return;

    final currentExerciseId = _lastLoadedExerciseId ?? widget.exerciseId;

    setState(() {
      _isSubmitting = true;
    });

    context.read<WritingPracticeBloc>().add(
      WritingPracticeEvent.submitSegment(
        exerciseId: currentExerciseId,
        segmentIndex: 0,
        userAnswer: _translationController.text.trim(),
      ),
    );

    setState(() {
      _credits--;
      _isSubmitted = true;
    });
  }

  void _handleNextSentence() {
    final currentExerciseId = _lastLoadedExerciseId ?? widget.exerciseId;
    final currentIndex = widget.exercises.indexWhere(
      (e) => e.id == currentExerciseId,
    );

    int? nextIndex;
    for (int i = currentIndex + 1; i < widget.exercises.length; i++) {
      final exercise = widget.exercises[i];
      if (exercise.status != 'completed' &&
          !_completedInSession.contains(exercise.id)) {
        nextIndex = i;
        break;
      }
    }

    if (nextIndex != null) {
      final nextExercise = widget.exercises[nextIndex];

      context.read<WritingPracticeBloc>().add(
        WritingPracticeEvent.getExerciseDetail(
          exerciseId: nextExercise.id,
          forceRefresh: false,
        ),
      );

      setState(() {
        _translationController.clear();
        _feedback = null;
        _isSubmitted = false;
        _points += 10;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            '🎉 Congratulations! You have completed all exercises!',
          ),
          backgroundColor: AppColors.success,
          duration: Duration(seconds: 2),
        ),
      );
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          Navigator.of(context).pop();
        }
      });
    }
  }

  void _showNoCreditsDialog() {
    showNoCreditsDialog(context);
  }

  void _showDictionary() {
    // Convert WritingVocabulary to VocabularyItem
    final vocabularyItems =
        _vocabs
            .map(
              (vocab) => VocabularyItem(
                word: vocab.keyword,
                type: vocab.type,
                meaning: vocab.details.meaning,
                example: vocab.example,
                pronunciation: vocab.details.pronunciation,
              ),
            )
            .toList();

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dictionary',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return DictionaryModal(
          vocabularyItems: vocabularyItems,
          vocabularyRepository: getIt<VocabularyRepository>(),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
    );
  }

  Widget _buildDictionaryFAB() {
    return DraggableDictionaryBubble(
      vocabCount: _vocabs.length,
      onTap: _showDictionary,
    );
  }

  void _quit() {
    showQuitExerciseDialog(context);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _quit();
      },
      child: BlocConsumer<WritingPracticeBloc, WritingPracticeState>(
        listener: (context, state) {
          if (state.failure != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.failure?.message ?? 'Error occurred'),
                backgroundColor: Colors.red,
              ),
            );
          }

          if (state.currentHints.isNotEmpty &&
              _currentHints != state.currentHints &&
              !_hasShownHintModal) {
            _currentHints = state.currentHints;
            _hasShownHintModal = true;
            final hints = state.currentHints;
            if (hints.isNotEmpty) {
              final firstHint = hints.first;
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                enableDrag: true,
                isDismissible: true,
                builder:
                    (context) => HintModal(
                      hint: HintItem(
                        phrase: firstHint.keyword,
                        type: firstHint.type,
                        meaning: firstHint.details.meaning,
                        example: firstHint.example,
                        pronunciation: firstHint.details.pronunciation,
                      ),
                    ),
              ).then((_) {
                setState(() {
                  _hasShownHintModal = false;
                });
              });
            }
          }

          if (state.lastSubmitResponse != null && _isSubmitted) {
            final response = state.lastSubmitResponse!;
            final currentExerciseId =
                _lastLoadedExerciseId ?? widget.exerciseId;

            setState(() {
              _credits -= response.creditsUsed;
              _points += response.pointsEarned;

              if (response.feedback.isCorrect) {
                _completedInSession.add(currentExerciseId);

                _feedback = SentenceFeedback(
                  isCorrect: true,
                  accuracy: response.feedback.accuracy,
                  message: response.feedback.overallFeedback,
                  correctedSentence:
                      response.feedback.correctedSentence.isNotEmpty
                          ? response.feedback.correctedSentence
                          : null,
                );
              } else {
                _feedback = SentenceFeedback(
                  isCorrect: false,
                  accuracy: response.feedback.accuracy,
                  message: response.feedback.overallFeedback,
                  suggestionSentence:
                      response.feedback.suggestionSentence.isNotEmpty
                          ? response.feedback.suggestionSentence
                          : null,
                  suggestions:
                      response.feedback.errors.map((error) {
                        final errorMap = error as Map<String, dynamic>;
                        return WordSuggestion(
                          type: errorMap['type'] as String? ?? '',
                          wrongWord: errorMap['position'] as String? ?? '',
                          correctWord: errorMap['suggestion'] as String? ?? '',
                          explanation: errorMap['description'] as String? ?? '',
                        );
                      }).toList(),
                );
                _shakeController.forward(from: 0);
              }
              _hasShownHintModal = false;
              _isSubmitting = false;
            });
          }

          if (state.currentSegment != null) {
            setState(() {
              _currentSentence = state.currentSegment!;
            });
          }

          if (state.currentExercise != null) {
            final isNewExercise =
                _lastLoadedExerciseId != state.currentExercise!.id;

            setState(() {
              _vocabs = state.currentExercise!.vocabs;

              _hasShownHintModal = false;
              if (isNewExercise) {
                _feedback = null;
                _isSubmitted = false;
                _translationController.clear();
                _lastLoadedExerciseId = state.currentExercise!.id;
              }
            });
          }
        },
        builder: (context, state) {
          if (state.isLoading && state.currentExercise == null) {
            return const Scaffold(
              backgroundColor: Color(0xFFFCFCFC),
              body: Loading(),
            );
          }

          if (state.currentExercise == null) {
            return Scaffold(
              backgroundColor: const Color(0xFFFCFCFC),
              appBar: AppBar(
                title: const Text('Sentence Writing'),
                backgroundColor: const Color(0xFFF9B208).withValues(alpha: 0.1),
              ),
              body: const Center(child: Text('Exercise not found')),
            );
          }

          return Scaffold(
            backgroundColor: const Color(0xFFFCFCFC),
            appBar: AppBar(
              title: Text(
                'Sentence Writing',
                style: AppStyle.subHeadingMedium.copyWith(
                  color: AppColors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
              backgroundColor: const Color(0xFFF9B208).withValues(alpha: 0.1),
              foregroundColor: AppColors.black,
              centerTitle: true,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _quit,
                tooltip: 'Quit Exercise',
              ),
              elevation: 0,
            ),
            body: Stack(
              children: [
                Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header with Vietnamese sentence and credits/points
                            _buildHeader(),
                            const SizedBox(height: 24),

                            // Translation Input Section (includes buttons)
                            _buildTranslationInput(),
                            const SizedBox(height: 24),

                            // Feedback Section
                            _buildFeedbackSection(),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                // Draggable Dictionary Bubble
                if (_vocabs.isNotEmpty) _buildDictionaryFAB(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        // Credits and Points Row
        CreditsPointsBadges(
          credits: _credits,
          points: _points,
          creditsColor: const Color(0xFFF9B208),
          pointsColor: AppColors.blue,
        ),
        const SizedBox(height: 16),

        // Vietnamese Sentence Card
        VietnameseSentenceCard(
          sentence: _currentSentence,
          accentColor: const Color(0xFFF9B208),
          fontSize: 20,
        ),
      ],
    );
  }

  Widget _buildTranslationInput() {
    return AnimatedBuilder(
      animation: _shakeController,
      builder: (context, child) {
        final offset = sin(_shakeController.value * 2 * pi) * 5;
        return Transform.translate(offset: Offset(offset, 0), child: child);
      },
      child: TranslationInputSection(
        controller: _translationController,
        onHintTap: _handleHint,
        onSubmit: _handleSubmit,
        credits: _credits,
        isSubmitting: _isSubmitting,
      ),
    );
  }

  Widget _buildFeedbackSection() {
    return FeedbackSectionWidget(
      feedback: _feedback,
      isSubmitted: _isSubmitted,
      onNextSentence: _feedback?.isCorrect == true ? _handleNextSentence : null,
      accentColor: const Color(0xFFF9B208),
    );
  }
}
