import 'package:ielts_learning/core/base/api_response.dart';
import 'package:ielts_learning/models/listening_practice_model.dart';
import 'package:ielts_learning/models/setting_model.dart';
import 'package:ielts_learning/data/repositories/practice_listening_repository.dart';
import 'package:ielts_learning/data/repositories/setting_repository.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ielts_learning/screens/practice/listening_practice/utils/listening_practice.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'listening_practive_bloc.freezed.dart';
part 'listening_practive_event.dart';
part 'listening_practive_state.dart';

@injectable
class ListeningPracticeBloc
    extends Bloc<ListeningPracticeEvent, ListeningPracticeState> {
  final PracticeListeningRepository _practiceListeningRepository;
  final SettingRepository _settingRepository;
  final Logger _logger;

  ListeningPracticeBloc(
    this._practiceListeningRepository,
    this._settingRepository,
    this._logger,
  ) : super(const ListeningPracticeState()) {
    on<ListeningPracticeEvent>((event, emit) async {
      switch (event) {
        case _GetCategories _:
          await _onGetCategories(emit);
          break;
        case _GetSessions event:
          await _onGetSessions(emit, event.categoryId);
          break;
        case _GetLessonDetails event:
          await _onGetLessonDetails(emit, event.lessonId);
          break;
        case _SubmitAnswer event:
          await _onSubmitAnswer(emit, event.body);
          break;
        case _UpdateAnswer event:
          _onUpdateAnswer(emit, event.questionId, event.answer);
          break;
        case _CheckAnswer event:
          await _onCheckAnswer(emit, event.questionId);
          break;
        case _ClearAnswer event:
          _onClearAnswer(emit, event.questionId);
          break;
        case _LoadSettings _:
          _onLoadSettings(emit);
          break;
        case _UpdateAutoReplayCount event:
          await _onUpdateAutoReplayCount(emit, event.count);
          break;
        case _UpdateTimeBetweenRepeat event:
          await _onUpdateTimeBetweenRepeat(emit, event.seconds);
          break;
        case _UpdateTextSize event:
          await _onUpdateTextSize(emit, event.size);
          break;
        case _UpdateShowNextWordHint event:
          await _onUpdateShowNextWordHint(emit, event.show);
          break;
        case _UpdatePlaybackSpeed event:
          _onUpdatePlaybackSpeed(emit, event.speed);
          break;
        case _PlayAudio _:
          _onPlayAudio(emit);
          break;
        case _PauseAudio _:
          _onPauseAudio(emit);
          break;
        case _SeekAudio event:
          _onSeekAudio(emit, event.position);
          break;
        case _SetAudioPlaying event:
          _onSetAudioPlaying(emit, event.isPlaying);
          break;
        case _AudioCompleted _:
          _onAudioCompleted(emit);
          break;
        case _GoToQuestion event:
          _onGoToQuestion(emit, event.index);
          break;
      }
    });

    // Load settings on initialization
    add(const ListeningPracticeEvent.loadSettings());
  }

  Future<void> _onGetCategories(Emitter<ListeningPracticeState> emit) async {
    try {
      emit(state.copyWith(isLoadingCategories: true));

      final response = await _practiceListeningRepository.getCategories();
      _logger.d('Get categories response: $response');
      response.fold(
        onSuccess: (success) {
          _logger.d('Get categories success: ${success.data}');
          emit(
            state.copyWith(
              isLoadingCategories: false,
              categories: success.data,
            ),
          );
        },
        onFailure: (failure) {
          _logger.d('Get categories failure: ${failure.message}');
          emit(state.copyWith(failure: failure));
        },
      );
    } catch (e) {
      _logger.e('Get categories error: $e');
      emit(
        state.copyWith(
          failure: Failure(message: e.toString(), statusCode: 500),
        ),
      );
    }
  }

  Future<void> _onGetSessions(
    Emitter<ListeningPracticeState> emit,
    int categoryId,
  ) async {
    try {
      emit(state.copyWith(isLoadingSessions: true));

      final response = await _practiceListeningRepository
          .getSessionsByCategoryId(categoryId);

      response.fold(
        onSuccess: (success) {
          _logger.d('Get sessions success: ${success.data}');
          emit(
            state.copyWith(isLoadingSessions: false, sessions: success.data),
          );
        },
        onFailure: (failure) {
          _logger.d('Get sessions failure: ${failure.message}');
          emit(state.copyWith(failure: failure));
        },
      );
    } catch (e) {
      _logger.e('Get sessions error: $e');
      emit(
        state.copyWith(
          failure: Failure(message: e.toString(), statusCode: 500),
        ),
      );
    }
  }

  Future<void> _onGetLessonDetails(
    Emitter<ListeningPracticeState> emit,
    int lessonId,
  ) async {
    try {
      emit(
        state.copyWith(isLoadingLessonDetails: true, currentLessonId: lessonId),
      );

      // Find lesson details from sessions
      LessionDetailPracticeListening? lessonDetail;
      for (final session in state.sessions) {
        final lesson = session.lessonsListening.firstWhere(
          (l) => l.id == lessonId,
          orElse: () => const LessonListeningPractice(),
        );
        if (lesson.id == lessonId) {
          lessonDetail = lesson.lessonDetailListening;
          break;
        }
      }

      if (lessonDetail != null) {
        final checkedQuestions = <int, bool>{};
        final userAnswers = <int, String>{};
        for (var question in lessonDetail.questionsListening) {
          if (question.isAnswered) {
            checkedQuestions[question.id] = true;
            userAnswers[question.id] = question.content;
          }
        }
        emit(
          state.copyWith(
            isLoadingLessonDetails: false,
            currentLessonDetail: lessonDetail,
            userAnswers: userAnswers,
            checkedQuestions: checkedQuestions,
          ),
        );
      } else {
        emit(
          state.copyWith(
            isLoadingLessonDetails: false,
            failure: const Failure(
              message: 'Lesson not found',
              statusCode: 404,
            ),
          ),
        );
      }
    } catch (e) {
      _logger.e('Get lesson details error: $e');
      emit(
        state.copyWith(
          isLoadingLessonDetails: false,
          failure: Failure(message: e.toString(), statusCode: 500),
        ),
      );
    }
  }

  void _onUpdateAnswer(
    Emitter<ListeningPracticeState> emit,
    int questionId,
    String answer,
  ) {
    final updatedAnswers = Map<int, String>.from(state.userAnswers);
    updatedAnswers[questionId] = answer;
    emit(state.copyWith(userAnswers: updatedAnswers));
  }

  Future<void> _onCheckAnswer(
    Emitter<ListeningPracticeState> emit,
    int questionId,
  ) async {
    final updatedChecked = Map<int, bool>.from(state.checkedQuestions);
    updatedChecked[questionId] = true;
    emit(state.copyWith(checkedQuestions: updatedChecked));
    final question = state.currentLessonDetail?.questionsListening.firstWhere(
      (q) => q.id == questionId,
    );
    if (question == null) return;

    final isCorrect = ListeningPracticeUtils().isAnswerCorrect(
      state.userAnswers[questionId] ?? '',
      question.content,
    );
    // check xem đã từng đáp án chưa
    final isAnswered = question.isAnswered;

    if (isCorrect && !isAnswered) {
      // Find the current lesson, session, and category
      int categoryId = 0;
      int sessionId = 0;
      final lessonId = state.currentLessonId ?? 0;

      for (final session in state.sessions) {
        final lesson = session.lessonsListening.firstWhere(
          (l) => l.id == lessonId,
          orElse: () => const LessonListeningPractice(),
        );
        if (lesson.id == lessonId) {
          sessionId = session.id;
          categoryId = session.categoryListening.id;
          break;
        }
      }

      await _onSubmitAnswer(
        emit,
        SubmitPracticeListening(
          questionId: questionId,
          categoryId: categoryId,
          sessionId: sessionId,
          lessonId: lessonId,
        ),
      );
    }
  }

  Future<void> _onSubmitAnswer(
    Emitter<ListeningPracticeState> emit,
    SubmitPracticeListening body,
  ) async {
    try {
      emit(state.copyWith(isLoadingAnswers: true));
      final response = await _practiceListeningRepository.submitAnswer(body);
      response.fold(
        onSuccess: (success) {
          _logger.d('Submit answer success');

          // Update progress in state immediately
          final updatedSessions = _updateSessionsProgress(
            sessions: state.sessions,
            categoryId: body.categoryId,
            sessionId: body.sessionId,
            lessonId: body.lessonId,
            questionId: body.questionId,
          );

          final updatedCategories = _updateCategoriesProgress(
            categories: state.categories,
            categoryId: body.categoryId,
            sessions: updatedSessions,
          );

          final updatedLessonDetail = _updateLessonDetailProgress(
            lessonDetail: state.currentLessonDetail,
            questionId: body.questionId,
          );

          emit(
            state.copyWith(
              isLoadingAnswers: false,
              sessions: updatedSessions,
              categories: updatedCategories,
              currentLessonDetail: updatedLessonDetail,
            ),
          );
        },
        onFailure: (failure) {
          _logger.d('Submit answer failure: ${failure.message}');
          emit(state.copyWith(isLoadingAnswers: false, failure: failure));
        },
      );
    } catch (e) {
      _logger.e('Submit answer error: $e');
      emit(
        state.copyWith(
          isLoadingAnswers: false,
          failure: Failure(message: e.toString(), statusCode: 500),
        ),
      );
    }
  }

  List<SessionListeningPractice> _updateSessionsProgress({
    required List<SessionListeningPractice> sessions,
    required int categoryId,
    required int sessionId,
    required int lessonId,
    required int questionId,
  }) {
    return sessions.map((session) {
      if (session.id == sessionId) {
        final updatedLessons =
            session.lessonsListening.map((lesson) {
              if (lesson.id == lessonId) {
                // Mark the question as answered
                final updatedQuestions =
                    lesson.lessonDetailListening.questionsListening.map((
                      question,
                    ) {
                      if (question.id == questionId) {
                        return question.copyWith(isAnswered: true);
                      }
                      return question;
                    }).toList();

                // Update lesson detail with updated questions
                final updatedLessonDetail = lesson.lessonDetailListening
                    .copyWith(questionsListening: updatedQuestions);

                // Calculate progress
                final totalQuestions = updatedQuestions.length;
                final answeredQuestions =
                    updatedQuestions.where((q) => q.isAnswered).length;
                final newProgress =
                    totalQuestions > 0
                        ? (answeredQuestions / totalQuestions) * 100
                        : 0.0;

                // Update lesson with new progress and questions
                return lesson.copyWith(
                  progressLesson: newProgress,
                  lessonDetailListening: updatedLessonDetail,
                );
              }
              return lesson;
            }).toList();

        // Calculate session progress based on all lessons
        final totalLessonProgress = updatedLessons.fold<double>(
          0.0,
          (sum, lesson) => sum + lesson.progressLesson,
        );
        final avgSessionProgress =
            updatedLessons.isNotEmpty
                ? totalLessonProgress / updatedLessons.length
                : 0.0;

        // Update session with new lessons and progress
        return session.copyWith(
          lessonsListening: updatedLessons,
          progressSession: avgSessionProgress,
        );
      }
      return session;
    }).toList();
  }

  List<CategoryPracticeListening> _updateCategoriesProgress({
    required List<CategoryPracticeListening> categories,
    required int categoryId,
    required List<SessionListeningPractice> sessions,
  }) {
    return categories.map((category) {
      if (category.id == categoryId) {
        // Get all sessions for this category
        final categorySessions =
            sessions
                .where((session) => session.categoryListening.id == categoryId)
                .toList();

        // Calculate category progress based on all sessions
        final totalSessionProgress = categorySessions.fold<double>(
          0.0,
          (sum, session) => sum + session.progressSession,
        );
        final avgCategoryProgress =
            categorySessions.isNotEmpty
                ? totalSessionProgress / categorySessions.length
                : 0.0;

        return category.copyWith(progressCategory: avgCategoryProgress);
      }
      return category;
    }).toList();
  }

  LessionDetailPracticeListening? _updateLessonDetailProgress({
    required LessionDetailPracticeListening? lessonDetail,
    required int questionId,
  }) {
    if (lessonDetail == null) return null;

    final updatedQuestions =
        lessonDetail.questionsListening.map((question) {
          if (question.id == questionId) {
            return question.copyWith(isAnswered: true);
          }
          return question;
        }).toList();

    return lessonDetail.copyWith(questionsListening: updatedQuestions);
  }

  void _onClearAnswer(Emitter<ListeningPracticeState> emit, int questionId) {
    final updatedAnswers = Map<int, String>.from(state.userAnswers);
    final updatedChecked = Map<int, bool>.from(state.checkedQuestions);

    updatedAnswers.remove(questionId);
    updatedChecked.remove(questionId);

    emit(
      state.copyWith(
        userAnswers: updatedAnswers,
        checkedQuestions: updatedChecked,
      ),
    );
  }

  void _onLoadSettings(Emitter<ListeningPracticeState> emit) {
    final settings = _settingRepository.getSettingPracticeListening();
    emit(
      state.copyWith(
        autoReplayCount: settings.autoReplayCount,
        timeBetweenRepeat: settings.timeBetweenRepeat,
        textSize: settings.textSize,
        showNextWordHint: settings.showNextWordHint,
      ),
    );
    }

  Future<void> _onUpdateAutoReplayCount(
    Emitter<ListeningPracticeState> emit,
    int count,
  ) async {
    emit(state.copyWith(autoReplayCount: count));
    await _saveSettings();
  }

  Future<void> _onUpdateTimeBetweenRepeat(
    Emitter<ListeningPracticeState> emit,
    int seconds,
  ) async {
    emit(state.copyWith(timeBetweenRepeat: seconds));
    await _saveSettings();
  }

  Future<void> _onUpdateTextSize(
    Emitter<ListeningPracticeState> emit,
    double size,
  ) async {
    emit(state.copyWith(textSize: size));
    await _saveSettings();
  }

  Future<void> _onUpdateShowNextWordHint(
    Emitter<ListeningPracticeState> emit,
    bool show,
  ) async {
    emit(state.copyWith(showNextWordHint: show));
    await _saveSettings();
  }

  void _onUpdatePlaybackSpeed(
    Emitter<ListeningPracticeState> emit,
    double speed,
  ) {
    emit(state.copyWith(playbackSpeed: speed));
  }

  void _onPlayAudio(Emitter<ListeningPracticeState> emit) {
    emit(state.copyWith(isPlaying: true));
  }

  void _onPauseAudio(Emitter<ListeningPracticeState> emit) {
    emit(state.copyWith(isPlaying: false));
  }

  void _onSeekAudio(Emitter<ListeningPracticeState> emit, Duration position) {
    // This is just for state management, actual seeking is handled by AudioPlayer in UI
    emit(state);
  }

  void _onSetAudioPlaying(
    Emitter<ListeningPracticeState> emit,
    bool isPlaying,
  ) {
    emit(state.copyWith(isPlaying: isPlaying));
  }

  void _onAudioCompleted(Emitter<ListeningPracticeState> emit) {
    final newReplayCount = state.currentReplayCount + 1;
    emit(state.copyWith(currentReplayCount: newReplayCount, isPlaying: false));
  }

  void _onGoToQuestion(Emitter<ListeningPracticeState> emit, int index) {
    emit(
      state.copyWith(
        currentQuestionIndex: index,
        currentReplayCount: 0,
        isPlaying: false,
      ),
    );
  }

  Future<void> _saveSettings() async {
    final settings = SettingPracticeListening(
      autoReplayCount: state.autoReplayCount,
      timeBetweenRepeat: state.timeBetweenRepeat,
      textSize: state.textSize,
      showNextWordHint: state.showNextWordHint,
    );
    await _settingRepository.saveSettingPracticeListening(settings);
  }
}
