import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ielts_learning/core/di/injection.dart';
import 'package:ielts_learning/data/repositories/vocabulary_repository.dart';
import 'package:ielts_learning/screens/practice/common/widgets/quit_exercise_dialog.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';
import '../../../../helpers/constants/writing_practice_constant.dart';
import '../../../../models/writing_practice_model.dart';
import '../../../common/widgets/loading.dart';
import '../bloc/writing_practice_bloc.dart';
import '../widgets/dictionary_modal.dart';
import '../widgets/draggable_dictionary_bubble.dart';
import '../widgets/hint_modal.dart';
import '../widgets/feedback_panel.dart';
import '../widgets/achievement_cards.dart';
import '../widgets/exercise_stats_bar.dart';
import '../widgets/vietnamese_text_card.dart';
import '../widgets/translation_input_section.dart';

class ExerciseDetailScreen extends StatefulWidget {
  final int exerciseId;
  final WritingExercise? exercise; // Optional, for backward compatibility

  const ExerciseDetailScreen({
    super.key,
    required this.exerciseId,
    this.exercise,
  });

  // Legacy constructor for backward compatibility
  factory ExerciseDetailScreen.fromExercise(WritingExercise exercise) {
    return ExerciseDetailScreen(
      exerciseId: int.tryParse(exercise.id) ?? 0,
      exercise: exercise,
    );
  }

  @override
  State<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends State<ExerciseDetailScreen> {
  late List<Sentence> _sentences;
  int _currentSentenceIndex = 0;
  final TextEditingController _translationController = TextEditingController();

  // User progress
  int _credits = 25;
  int _points = 820;
  final int _dayStreak = 1;

  // Feedback state
  SentenceFeedback? _currentFeedback;
  bool _showFeedback = false;

  // Vocabulary and hints
  List<WritingVocabulary> _vocabs = [];
  List<WritingVocabulary> _currentHints = [];
  bool _isSubmitting = false;
  bool _hasShownHintModal = false;

  // Track if we just received submit response to prevent feedback reset
  WritingSubmitResponse? _lastProcessedSubmitResponse;

  bool _isWaitingForAutoMove = false;

  bool _isInitialLoad = true;

  @override
  void initState() {
    super.initState();
    _loadSentences();

    _isWaitingForAutoMove = false;
    _showFeedback = false;
    _currentFeedback = null;
    _isInitialLoad = true;
    _translationController.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final currentState = context.read<WritingPracticeBloc>().state;
      _currentHints = currentState.currentHints;

      _lastProcessedSubmitResponse = currentState.lastSubmitResponse;

      final cachedExercise = await _getCachedExerciseDetail(widget.exerciseId);
      if (cachedExercise != null && mounted) {
        _loadSentencesFromExerciseDetail(cachedExercise, keepFeedback: false);
      }

      if (mounted) {
        context.read<WritingPracticeBloc>().add(
          WritingPracticeEvent.getExerciseDetail(
            exerciseId: widget.exerciseId,
            forceRefresh: true,
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _translationController.dispose();
    super.dispose();
  }

  void _loadSentences() {
    _sentences = [];
  }

  void _loadSentencesFromExerciseDetail(
    WritingExerciseDetail detail, {
    bool keepFeedback = false,
  }) async {
    final blocState = context.read<WritingPracticeBloc>().state;
    final blocIndex = blocState.currentSegmentIndex;

    final completedIndex = await _getCompletedSegmentIndex(widget.exerciseId);
    final currentWorkingIndex = await _getCurrentSegmentIndex(
      widget.exerciseId,
    );

    final sentences = <Sentence>[];

    if (detail.segments.isNotEmpty) {
      for (int i = 0; i < detail.segments.length; i++) {
        sentences.add(
          Sentence(
            index: i,
            vietnameseText: detail.segments[i],
            correctEnglishText: '',
          ),
        );
      }
    } else {
      if (detail.content.translation != null &&
          detail.content.translation!.isNotEmpty) {
        sentences.add(
          Sentence(
            index: 0,
            vietnameseText: detail.content.translation!,
            correctEnglishText: '',
          ),
        );
      }
    }

    setState(() {
      _sentences = sentences;
      _vocabs = detail.vocabs;

      if (_isWaitingForAutoMove) {
        return;
      }

      int targetIndex;

      if (currentWorkingIndex >= 0) {
        targetIndex = currentWorkingIndex;
      } else if (completedIndex >= 0) {
        targetIndex = completedIndex + 1;
      } else if (blocIndex > 0) {
        targetIndex = blocIndex;
      } else {
        targetIndex = detail.userProgress.currentSegmentIndex;
      }

      _currentSentenceIndex = targetIndex;

      if (_currentSentenceIndex >= sentences.length) {
        _currentSentenceIndex = sentences.length - 1;
      }

      context.read<WritingPracticeBloc>().add(
        WritingPracticeEvent.goToSegment(_currentSentenceIndex),
      );

      if (!keepFeedback) {
        _showFeedback = false;
        _currentFeedback = null;

        _hasShownHintModal = false;
      }
    });

    await _saveExerciseDetail(widget.exerciseId, detail);
  }

  Future<void> _saveCompletedSegmentIndex(
    int exerciseId,
    int segmentIndex,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'completed_segment_$exerciseId';
    await prefs.setInt(key, segmentIndex);
  }

  Future<void> _saveExerciseDetail(
    int exerciseId,
    WritingExerciseDetail detail,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'exercise_detail_$exerciseId';
    final json = jsonEncode(detail.toJson());
    await prefs.setString(key, json);
  }

  Future<WritingExerciseDetail?> _getCachedExerciseDetail(
    int exerciseId,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'exercise_detail_$exerciseId';
    final json = prefs.getString(key);
    if (json == null) return null;
    try {
      return WritingExerciseDetail.fromJson(jsonDecode(json));
    } catch (e) {
      return null;
    }
  }

  Future<int> _getCompletedSegmentIndex(int exerciseId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'completed_segment_$exerciseId';
    final index = prefs.getInt(key) ?? -1;
    return index;
  }

  Future<void> _saveCurrentSegmentIndex(
    int exerciseId,
    int segmentIndex,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'current_segment_$exerciseId';
    await prefs.setInt(key, segmentIndex);
  }

  Future<int> _getCurrentSegmentIndex(int exerciseId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'current_segment_$exerciseId';
    final index = prefs.getInt(key) ?? -1;
    return index;
  }

  Future<void> _clearCompletedSegmentIndex(int exerciseId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('completed_segment_$exerciseId');
    await prefs.remove('current_segment_$exerciseId');
  }

  Sentence get _currentSentence => _sentences[_currentSentenceIndex];

  double get _progress => (_currentSentenceIndex + 1) / _sentences.length;

  void _submitTranslation() {
    if (_translationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your translation'),
          backgroundColor: WritingColors.error,
        ),
      );
      return;
    }

    if (_credits < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Not enough credits!'),
          backgroundColor: WritingColors.error,
        ),
      );
      return;
    }

    final state = context.read<WritingPracticeBloc>().state;
    if (state.currentExercise == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Exercise not loaded'),
          backgroundColor: WritingColors.error,
        ),
      );
      return;
    }

    context.read<WritingPracticeBloc>().add(
      WritingPracticeEvent.submitSegment(
        exerciseId: widget.exerciseId,
        segmentIndex: _currentSentenceIndex,
        userAnswer: _translationController.text.trim(),
      ),
    );

    setState(() {
      _credits -= 1;
      _isSubmitting = true;
      _showFeedback = false;
    });
  }

  void _moveToNextSentence() {
    _isWaitingForAutoMove = false;

    if (_currentSentenceIndex < _sentences.length - 1) {
      final nextIndex = _currentSentenceIndex + 1;
      setState(() {
        _currentSentenceIndex = nextIndex;
        _translationController.clear();
        _showFeedback = false;
        _currentFeedback = null;
      });

      _saveCurrentSegmentIndex(widget.exerciseId, nextIndex);
    }
  }

  void _showHint() {
    context.read<WritingPracticeBloc>().add(
      WritingPracticeEvent.getHints(
        exerciseId: widget.exerciseId,
        segmentIndex: _currentSentenceIndex,
      ),
    );
  }

  Widget _buildDictionaryFAB() {
    return DraggableDictionaryBubble(
      vocabCount: _vocabs.length,
      onTap: _showDictionary,
    );
  }

  void _showDictionary() {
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

  void _showCompletionDialog() async {
    await _clearCompletedSegmentIndex(widget.exerciseId);

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            backgroundColor: AppColors.background,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  '🎉 Exercise Completed!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Great job! You completed all sentences correctly.',
                  textAlign: TextAlign.center,
                  style: AppStyle.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      _buildStatItem(
                        'Sentences Completed',
                        '${_sentences.length}/${_sentences.length}',
                        Icons.check_circle,
                      ),
                      const SizedBox(height: 12),
                      _buildStatItem('Accuracy', '100%', Icons.trending_up),
                      const SizedBox(height: 12),
                      _buildStatItem(
                        'Points Earned',
                        '+${_sentences.length * 10}',
                        Icons.star,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.orange,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Back to Exercises',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.success, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: AppStyle.bodySmall.copyWith(color: AppColors.textSecondary),
          ),
        ),
        Text(
          value,
          style: AppStyle.subHeadingMedium.copyWith(
            color: AppColors.success,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  void _quit() {
    showQuitExerciseDialog(context);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<WritingPracticeBloc, WritingPracticeState>(
      listener: (context, state) {
        if (state.lastSubmitResponse != null &&
            !state.isSubmitting &&
            state.lastSubmitResponse != _lastProcessedSubmitResponse) {
          final submitResponse = state.lastSubmitResponse!;

          _lastProcessedSubmitResponse = submitResponse;

          setState(() {
            _isSubmitting = false;

            _points += submitResponse.pointsEarned;

            final suggestions = <WordSuggestion>[];
            for (final error in submitResponse.feedback.errors) {
              if (error is Map<String, dynamic>) {
                suggestions.add(
                  WordSuggestion(
                    type: error['type']?.toString() ?? '',
                    wrongWord: error['position']?.toString() ?? '',
                    correctWord: error['suggestion']?.toString() ?? '',
                    explanation: error['description']?.toString(),
                  ),
                );
              }
            }

            _currentFeedback = SentenceFeedback(
              isCorrect: submitResponse.isCorrect,
              accuracy: submitResponse.accuracy,
              message: submitResponse.feedback.overallFeedback,
              suggestions: suggestions,
              correctedSentence: submitResponse.feedback.correctedSentence,
              suggestionSentence: submitResponse.feedback.suggestionSentence,
            );

            _sentences[_currentSentenceIndex] = _currentSentence.copyWith(
              userTranslation: _translationController.text,
              feedback: _currentFeedback,
              isCorrect: submitResponse.isCorrect,
              accuracy: submitResponse.accuracy,
            );

            _showFeedback = true;

             Future.delayed(const Duration(milliseconds: 500), () {
              if (mounted) {
                _translationController.clear();
              }
            });

            if (submitResponse.isExerciseCompleted) {
              Future.delayed(const Duration(milliseconds: 500), () {
                if (mounted) {
                  _showCompletionDialog();
                }
              });
            } else if (submitResponse.isCorrect) {
              _saveCompletedSegmentIndex(
                widget.exerciseId,
                _currentSentenceIndex,
              );
              _isWaitingForAutoMove = true;

              if (submitResponse.nextSegmentIndex > _currentSentenceIndex) {
                Future.delayed(const Duration(seconds: 5), () {
                  if (mounted) {
                    _moveToNextSentence();
                  }
                });
              }
            } else {
              _isWaitingForAutoMove = false;
              _saveCurrentSegmentIndex(
                widget.exerciseId,
                _currentSentenceIndex,
              );
            }
          });
        }

        if (state.currentExercise != null) {
          _loadSentencesFromExerciseDetail(
            state.currentExercise!,
            keepFeedback: !_isInitialLoad && _showFeedback,
          );
          _isInitialLoad = false;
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

        if (state.failure != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.failure?.message ?? 'Error occurred'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        if (state.isLoading && _sentences.isEmpty) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Loading(message: 'Loading exercise...', size: 150),
          );
        }

        if (state.failure != null && _sentences.isEmpty) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              title: const Text('Error'),
              backgroundColor: AppColors.orange.withOpacity(0.1),
            ),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    state.failure?.message ?? 'Failed to load exercise',
                    style: AppStyle.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<WritingPracticeBloc>().add(
                        WritingPracticeEvent.getExerciseDetail(
                          exerciseId: widget.exerciseId,
                          forceRefresh: true,
                        ),
                      );
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        if (_sentences.isEmpty) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              title: const Text('No Content'),
              backgroundColor: AppColors.orange.withOpacity(0.1),
            ),
            body: const Center(
              child: Text('No sentences available for this exercise'),
            ),
          );
        }

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) _quit();
          },
          child: Stack(
            children: [
              Scaffold(
                backgroundColor: AppColors.background,
                appBar: PreferredSize(
                  preferredSize: const Size.fromHeight(kToolbarHeight + 60),
                  child: Column(
                    children: [
                      AppBar(
                        title: Text(
                          state.currentExercise?.title ?? 'Exercise',
                          style: AppStyle.subHeadingMedium.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        backgroundColor: AppColors.orange.withOpacity(0.1),
                        foregroundColor: AppColors.black,
                        leading: IconButton(
                          icon: const Icon(Icons.arrow_back),
                          onPressed: _quit,
                          tooltip: 'Quit Exercise',
                        ),
                        elevation: 0,
                      ),
                      ExerciseStatsBar(
                        currentIndex: _currentSentenceIndex,
                        totalSentences: _sentences.length,
                        credits: _credits,
                        points: _points,
                        progress: _progress,
                      ),
                    ],
                  ),
                ),
                body: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    VietnameseTextCard(
                      sentences: _sentences,
                      currentIndex: _currentSentenceIndex,
                    ),
                    const SizedBox(height: 24),

                    TranslationInputSection(
                      controller: _translationController,
                      onHintTap: _showHint,
                      onSubmit: _submitTranslation,
                      credits: _credits,
                      isSubmitting: _isSubmitting,
                    ),
                    const SizedBox(height: 24),

                    if (_showFeedback && _currentFeedback != null)
                      FeedbackPanel(
                        feedback: _currentFeedback!,
                        onNextSentence: null,
                      ),

                    if (_showFeedback && _currentFeedback != null)
                      const SizedBox(height: 24),

                    AchievementCards(dayStreak: _dayStreak),
                  ],
                ),
              ),
              if (_vocabs.isNotEmpty) _buildDictionaryFAB(),
            ],
          ),
        );
      },
    );
  }
}
