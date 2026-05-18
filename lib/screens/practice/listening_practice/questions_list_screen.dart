import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:ielts_learning/models/listening_practice_model.dart';
import 'package:ielts_learning/models/study_time_model.dart';
import 'package:ielts_learning/core/services/study_time_tracker_service.dart';
import 'package:ielts_learning/screens/progress/bloc/study_time_bloc.dart';
import 'package:ielts_learning/screens/common/widgets/loading.dart';
import 'package:ielts_learning/screens/practice/listening_practice/bloc/listening_practive_bloc.dart';
import 'package:ielts_learning/screens/practice/listening_practice/utils/listening_practice.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/custom_appbar.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/question_number_list.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/overall_progress_card.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/audio_player_section.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/question_navigation_bar.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/answer_input_card.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/action_buttons_row.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/result_display_card.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/settings_bottom_sheet.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/simple_video_player.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:just_audio/just_audio.dart';

class QuestionsListScreen extends StatefulWidget {
  final int lessonId;
  final String? lessonTitle;

  const QuestionsListScreen({
    super.key,
    required this.lessonId,
    this.lessonTitle,
  });

  @override
  State<QuestionsListScreen> createState() => _QuestionsListScreenState();
}

class _QuestionsListScreenState extends State<QuestionsListScreen> {
  late AudioPlayer _audioPlayer;
  final TextEditingController _answerController = TextEditingController();
  StreamSubscription<Duration>? _positionSubscription;

  // Study time tracking
  late final StudyTimeTrackerService _tracker;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _loadLessonDetails();

    // Start tracking study time
    _tracker = GetIt.instance<StudyTimeTrackerService>();
    _tracker.startSession(SkillType.listening);
  }

  void _loadLessonDetails() {
    context.read<ListeningPracticeBloc>().add(
      ListeningPracticeEvent.getLessonDetails(widget.lessonId),
    );
  }

  void _setupAudioPlayer(String audioUrl) async {
    try {
      await _audioPlayer.setUrl(audioUrl);

      _audioPlayer.playerStateStream.listen((playerState) {
        if (mounted) {
          final bloc = context.read<ListeningPracticeBloc>();

          // Update playing state in bloc
          bloc.add(ListeningPracticeEvent.setAudioPlaying(playerState.playing));

          // Listen for playback completion and auto-replay
          if (playerState.processingState == ProcessingState.completed) {
            bloc.add(const ListeningPracticeEvent.audioCompleted());

            final state = bloc.state;
            if (state.currentReplayCount < state.autoReplayCount) {
              Future.delayed(Duration(seconds: state.timeBetweenRepeat), () {
                final questions =
                    state.currentLessonDetail?.questionsListening ?? [];
                if (state.currentQuestionIndex < questions.length) {
                  _playCurrentQuestion(
                    questions[state.currentQuestionIndex],
                    state,
                  );
                }
              });
            }
          }
        }
      });
    } catch (e) {
      debugPrint('Error setting up audio player: $e');
    }
  }

  void _playCurrentQuestion(
    QuestionPracticeListening question,
    ListeningPracticeState state,
  ) async {
    try {
      // Cancel previous subscription if exists
      await _positionSubscription?.cancel();

      final startTime = double.parse(question.timeStart);
      final endTime = double.parse(question.timeEnd);

      // Subscribe BEFORE playing to catch all position updates
      _positionSubscription = _audioPlayer.positionStream.listen((position) {
        final currentSeconds = position.inMilliseconds / 1000;

        // Stop when reaching or passing end time (with small buffer)
        if (currentSeconds >= endTime - 0.05) {
          _audioPlayer.pause();
          _positionSubscription?.cancel();
        }
      });

      await _audioPlayer.setSpeed(state.playbackSpeed);
      await _audioPlayer.seek(
        Duration(milliseconds: (startTime * 1000).round()),
      );
      await _audioPlayer.play();
    } catch (e) {
      debugPrint('Error playing audio: $e');
    }
  }

  void _listenAgain() {
    final bloc = context.read<ListeningPracticeBloc>();
    final state = bloc.state;
    final questions = state.currentLessonDetail?.questionsListening ?? [];

    if (state.currentQuestionIndex < questions.length) {
      // Cancel previous subscription before replaying
      _positionSubscription?.cancel();

      // Reset replay count in bloc
      bloc.add(ListeningPracticeEvent.goToQuestion(state.currentQuestionIndex));

      _playCurrentQuestion(questions[state.currentQuestionIndex], state);
    }
  }

  void _checkAnswer(int questionId) {
    if (_answerController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter your answer')));
      return;
    }

    context.read<ListeningPracticeBloc>().add(
      ListeningPracticeEvent.checkAnswer(questionId),
    );
  }

  void _clearAnswer(int questionId) {
    context.read<ListeningPracticeBloc>().add(
      ListeningPracticeEvent.clearAnswer(questionId),
    );
    _answerController.clear();
  }

  void _getHint() {
    final bloc = context.read<ListeningPracticeBloc>();
    final state = bloc.state;
    final questions = state.currentLessonDetail?.questionsListening ?? [];

    if (state.currentQuestionIndex < questions.length) {
      final currentQuestion = questions[state.currentQuestionIndex];
      final currentAnswer = _answerController.text;
      final correctAnswer = currentQuestion.content;

      final hintAnswer = ListeningPracticeUtils().getHint(
        currentAnswer,
        correctAnswer,
      );

      // Update answer in controller and bloc
      _answerController.text = hintAnswer;
      bloc.add(
        ListeningPracticeEvent.updateAnswer(
          questionId: currentQuestion.id,
          answer: hintAnswer,
        ),
      );
    }
  }

  void _goToQuestion(int index) {
    // Cancel audio subscription when switching questions
    _positionSubscription?.cancel();
    _audioPlayer.pause();

    context.read<ListeningPracticeBloc>().add(
      ListeningPracticeEvent.goToQuestion(index),
    );
  }

  void _showSettingsModal(ListeningPracticeState state) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (modalContext) {
        return SettingsBottomSheet(
          autoReplayCount: state.autoReplayCount,
          timeBetweenRepeat: state.timeBetweenRepeat,
          textSize: state.textSize,
          showNextWordHint: state.showNextWordHint,
          onAutoReplayCountChanged: (value) {
            context.read<ListeningPracticeBloc>().add(
              ListeningPracticeEvent.updateAutoReplayCount(value),
            );
          },
          onTimeBetweenRepeatChanged: (value) {
            context.read<ListeningPracticeBloc>().add(
              ListeningPracticeEvent.updateTimeBetweenRepeat(value),
            );
          },
          onTextSizeChanged: (value) {
            context.read<ListeningPracticeBloc>().add(
              ListeningPracticeEvent.updateTextSize(value),
            );
          },
          onShowNextWordHintChanged: (value) {
            context.read<ListeningPracticeBloc>().add(
              ListeningPracticeEvent.updateShowNextWordHint(value),
            );
          },
        );
      },
    );
  }

  @override
  void deactivate() {
    // Save study time when widget is being deactivated
    _saveStudyTime();
    super.deactivate();
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _audioPlayer.dispose();
    _answerController.dispose();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundSecondary,
      appBar: CustomAppBar(
        title: widget.lessonTitle ?? 'Listening Practice',
        backgroundColor: AppColors.blueLight.withOpacity(0.2),
        foregroundColor: AppColors.black,
        titleColor: AppColors.black,
        onBackTap: () => Navigator.pop(context),
        customActions: [
          BlocBuilder<ListeningPracticeBloc, ListeningPracticeState>(
            builder: (context, state) {
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: GestureDetector(
                  onTap: () => _showSettingsModal(state),
                  child: const Icon(Icons.settings_outlined),
                ),
              );
            },
          ),
        ],
      ),
      body: BlocConsumer<ListeningPracticeBloc, ListeningPracticeState>(
        listener: (context, state) {
          // Setup audio player when lesson details are loaded
          if (state.currentLessonDetail != null && !_audioPlayer.playing) {
            final audioUrl = state.currentLessonDetail!.fullAudioUrl;
            if (audioUrl.isNotEmpty) {
              _setupAudioPlayer(audioUrl);
            }
          }

          // Update answer controller when question changes or answer is cleared
          if (state.currentLessonDetail != null) {
            final questions = state.currentLessonDetail!.questionsListening;
            if (state.currentQuestionIndex < questions.length) {
              final currentQuestion = questions[state.currentQuestionIndex];
              final answer = state.userAnswers[currentQuestion.id];
              final newText = answer ?? currentQuestion.defaultInput;
              if (newText != _answerController.text) {
                _answerController.text = newText;
              }
            }
          }
        },
        builder: (context, state) {
          if (state.isLoadingLessonDetails) {
            return const Loading();
          }

          if (state.currentLessonDetail == null) {
            return const Center(child: Text('No lesson details available'));
          }

          final lessonDetail = state.currentLessonDetail!;
          final questions = lessonDetail.questionsListening;

          if (questions.isEmpty) {
            return const Center(child: Text('No questions available'));
          }

          final currentQuestion = questions[state.currentQuestionIndex];
          final isChecked = state.checkedQuestions[currentQuestion.id] ?? false;
          final userAnswer = state.userAnswers[currentQuestion.id] ?? '';

          return Column(
            children: [
              // Question Number List
              QuestionNumberList(
                currentIndex: state.currentQuestionIndex,
                questions: questions,
                isAnswerCorrect: (index) {
                  final q = questions[index];
                  final answer = state.userAnswers[q.id] ?? '';
                  return ListeningPracticeUtils().isAnswerCorrect(
                    answer,
                    q.content,
                  );
                },
                checkedQuestions: state.checkedQuestions,
                onQuestionTap: _goToQuestion,
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (lessonDetail.isVideo &&
                          lessonDetail.fullAudioUrl.isNotEmpty)
                        StreamBuilder<Duration>(
                          stream: _audioPlayer.positionStream,
                          builder: (context, snapshot) {
                            final position = snapshot.data ?? Duration.zero;
                            final startTime = double.parse(
                              currentQuestion.timeStart,
                            );
                            final endTime = double.parse(
                              currentQuestion.timeEnd,
                            );
                            final currentPosition =
                                position.inMilliseconds / 1000;

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: SimpleVideoPlayer(
                                videoUrl: lessonDetail.fullAudioUrl,
                                startTime: startTime,
                                endTime: endTime,
                                currentAudioPosition: currentPosition,
                                isAudioPlaying: state.isPlaying,
                                playbackSpeed: state.playbackSpeed,
                              ),
                            );
                          },
                        ),

                      // Overall Progress Indicator
                      OverallProgressCard(
                        completedCount: state.checkedQuestions.length,
                        totalCount: questions.length,
                      ),
                      const SizedBox(height: 16),

                      // Audio Player Section
                      StreamBuilder<Duration>(
                        stream: _audioPlayer.positionStream,
                        builder: (context, snapshot) {
                          final position = snapshot.data ?? Duration.zero;
                          final startTime = currentQuestion.timeStart;
                          final endTime = currentQuestion.timeEnd;
                          final duration =
                              double.parse(endTime) - double.parse(startTime);
                          final currentPosition =
                              (position.inMilliseconds / 1000) -
                              double.parse(startTime);

                          print('startTime: $startTime');
                          print('endTime: $endTime');
                          print('position: $position');
                          print('currentPosition: $currentPosition');
                          print('duration: $duration');
                          print('--------------------------------');

                          return AudioPlayerSection(
                            isPlaying: state.isPlaying,
                            playbackSpeed: state.playbackSpeed,
                            currentPosition: currentPosition,
                            duration: duration,
                            onPlayPause:
                                () => _playCurrentQuestion(
                                  currentQuestion,
                                  state,
                                ),
                            onSpeedChanged: (value) {
                              context.read<ListeningPracticeBloc>().add(
                                ListeningPracticeEvent.updatePlaybackSpeed(
                                  value,
                                ),
                              );
                              _audioPlayer.setSpeed(value);
                            },
                            onSeek: (value) {
                              final seekTime =
                                  double.parse(startTime) + (value * duration);
                              _audioPlayer.seek(
                                Duration(
                                  milliseconds: (seekTime * 1000).round(),
                                ),
                              );
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 20),

                      // Question Navigation
                      QuestionNavigationBar(
                        currentIndex: state.currentQuestionIndex,
                        totalQuestions: questions.length,
                        onPrevious:
                            state.currentQuestionIndex > 0
                                ? () => _goToQuestion(
                                  state.currentQuestionIndex - 1,
                                )
                                : null,
                        onNext:
                            state.currentQuestionIndex < questions.length - 1
                                ? () => _goToQuestion(
                                  state.currentQuestionIndex + 1,
                                )
                                : null,
                      ),
                      const SizedBox(height: 24),

                      // Answer Input
                      AnswerInputCard(
                        controller: _answerController,
                        textSize: state.textSize,
                        showHint: state.showNextWordHint,
                        hints: currentQuestion.hints,
                        enabled: !isChecked,
                        getHint: _getHint,
                        onChanged: (value) {
                          context.read<ListeningPracticeBloc>().add(
                            ListeningPracticeEvent.updateAnswer(
                              questionId: currentQuestion.id,
                              answer: value,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),

                      // Action Buttons
                      if (!isChecked)
                        ActionButtonsRow(
                          onListenAgain: _listenAgain,
                          onCheck: () => _checkAnswer(currentQuestion.id),
                        )
                      else
                        // Redo Button for checked answers
                        ElevatedButton.icon(
                          onPressed: () => _clearAnswer(currentQuestion.id),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Làm lại'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.blue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),

                      // Result Display
                      if (isChecked)
                        ResultDisplayCard(
                          isCorrect: ListeningPracticeUtils().isAnswerCorrect(
                            userAnswer,
                            currentQuestion.content,
                          ),
                          wordComparison: ListeningPracticeUtils()
                              .getWordComparison(
                                userAnswer,
                                currentQuestion.content,
                              ),
                          textSize: state.textSize,
                        ),

                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
