import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ielts_learning/core/di/injection.dart';
import 'package:ielts_learning/data/repositories/vocabulary_repository.dart';
import 'package:ielts_learning/screens/common/widgets/loading.dart';
import 'package:ielts_learning/screens/practice/common/widgets/quit_exercise_dialog.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';
import '../../../../models/writing_practice_model.dart';
import '../bloc/writing_practice_bloc.dart';
import '../widgets/dictionary_modal.dart';
import '../widgets/draggable_dictionary_bubble.dart';
import '../widgets/exercise_stats_bar.dart';
import '../widgets/feedback_panel.dart';
import '../widgets/hint_modal.dart';
import '../widgets/translation_input_section.dart';
import '../widgets/vietnamese_text_card.dart';

class IELTSTaskScreen extends StatefulWidget {
  final int exerciseId;

  const IELTSTaskScreen({super.key, required this.exerciseId});

  @override
  State<IELTSTaskScreen> createState() => _IELTSTaskScreenState();
}

class _IELTSTaskScreenState extends State<IELTSTaskScreen>
    with SingleTickerProviderStateMixin {
  // Exercise data
  WritingExerciseDetail? _exerciseDetail;
  List<Sentence> _sentences = [];
  int _currentSentenceIndex = 0;
  final TextEditingController _translationController = TextEditingController();

  // Vocabulary and hints
  List<WritingVocabulary> _vocabs = [];
  List<WritingVocabulary> _currentHints = [];
  bool _isSubmitting = false;
  bool _hasShownHintModal = false;

  // Feedback state
  bool _showFeedback = false;
  SentenceFeedback? _currentFeedback;

  // Track if we just received submit response to prevent feedback reset
  WritingSubmitResponse? _lastProcessedSubmitResponse;

  bool _isWaitingForAutoMove = false;

  bool _isInitialLoad = true;

  // Animation
  late AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _loadSentences();
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _isWaitingForAutoMove = false;
    _showFeedback = false;
    _currentFeedback = null;
    _isInitialLoad = true;
    _translationController.clear(); 

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final currentState = context.read<WritingPracticeBloc>().state;

      _lastProcessedSubmitResponse = currentState.lastSubmitResponse;

      final cachedExercise = await _getCachedExerciseDetail(widget.exerciseId);
      if (cachedExercise != null && mounted) {
        _loadSentencesFromExerciseDetail(cachedExercise, keepFeedback: false);
      }
    });
  }

  @override
  void dispose() {
    _translationController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  void _loadSentences() {
    context.read<WritingPracticeBloc>().add(
      WritingPracticeEvent.getExerciseDetail(
        exerciseId: widget.exerciseId,
        forceRefresh: true,
      ),
    );
  }

  Future<void> _saveCompletedSegmentIndex(
    int exerciseId,
    int segmentIndex,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'completed_segment_$exerciseId';
    await prefs.setInt(key, segmentIndex);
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
    }

    setState(() {
      _exerciseDetail = detail;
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

  double get _progress => (_currentSentenceIndex + 1) / _sentences.length;

  void _submitTranslation() {
    if (_translationController.text.trim().isEmpty) {
      _shakeController.forward(from: 0);
      return;
    }

    if (_isSubmitting) return;

    setState(() {
      _isSubmitting = true;
    });

    context.read<WritingPracticeBloc>().add(
      WritingPracticeEvent.submitSegment(
        exerciseId: widget.exerciseId,
        segmentIndex: _currentSentenceIndex,
        userAnswer: _translationController.text.trim(),
      ),
    );
  }

  void _nextSentence() {
    _isWaitingForAutoMove = false;

    if (_currentSentenceIndex < _sentences.length - 1) {
      final nextIndex = _currentSentenceIndex + 1;
      setState(() {
        _currentSentenceIndex = nextIndex;
        _translationController.clear();
        _currentFeedback = null;
        _showFeedback = false;
      });

      _saveCurrentSegmentIndex(widget.exerciseId, nextIndex);
    } else {
      _showCompletionDialog();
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
            title: const Text('🎉 Exercise Completed!'),
            content: const Text('Great job! You completed all segments.'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: const Text('Back to Exercises'),
              ),
            ],
          ),
    );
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
                    _nextSentence();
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
          setState(() {
            _isSubmitting = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.failure!.message),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      builder: (context, state) {
        if (state.isLoading && _sentences.isEmpty) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(child: Loading()),
          );
        }

        if (_exerciseDetail == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              title: const Text('Error'),
              backgroundColor: const Color(0xFFF9B208).withValues(alpha: 0.1),
            ),
            body: const Center(child: Text('Failed to load exercise')),
          );
        }

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) showQuitExerciseDialog(context);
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
                          'IELTS WRITING',
                          style: AppStyle.subHeadingMedium.copyWith(
                            color: AppColors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        backgroundColor: const Color(
                          0xFFF9B208,
                        ).withValues(alpha: 0.1),
                        foregroundColor: AppColors.black,
                        centerTitle: true,
                        leading: IconButton(
                          icon: const Icon(Icons.arrow_back),
                          onPressed: () => showQuitExerciseDialog(context),
                          tooltip: 'Quit Exercise',
                        ),
                        elevation: 0,
                      ),
                      ExerciseStatsBar(
                        currentIndex: _currentSentenceIndex,
                        totalSentences: _sentences.length,
                        credits: 0,
                        points: 0,
                        progress: _progress,
                      ),
                    ],
                  ),
                ),
                body: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Question: ',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFF9B208),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            _exerciseDetail!.title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E1E1E),
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    if (_exerciseDetail!.chartUrl != null) ...[
                      _buildChartImage(),
                      const SizedBox(height: 24),
                    ],

                    VietnameseTextCard(
                      sentences: _sentences,
                      currentIndex: _currentSentenceIndex,
                    ),
                    const SizedBox(height: 24),

                    TranslationInputSection(
                      controller: _translationController,
                      onHintTap: _showHint,
                      onSubmit: _submitTranslation,
                      credits: 0,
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
                    const SizedBox(height: 10),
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

  Widget _buildChartImage() {
    return Container(
      height: 280,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          _exerciseDetail!.chartUrl!,
          fit: BoxFit.contain,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: CircularProgressIndicator(
                value:
                    loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                        : null,
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return const Center(
              child: Icon(Icons.broken_image, size: 48, color: Colors.grey),
            );
          },
        ),
      ),
    );
  }
}
