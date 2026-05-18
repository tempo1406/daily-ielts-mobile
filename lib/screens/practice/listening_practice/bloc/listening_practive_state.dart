part of 'listening_practive_bloc.dart';

@freezed
sealed class ListeningPracticeState with _$ListeningPracticeState {
  const factory ListeningPracticeState({
    Failure? failure,
    @Default(false) bool isLoading,
    @Default(false) bool isLoadingCategories,
    @Default(false) bool isLoadingSessions,
    @Default(false) bool isLoadingLessonDetails,
    @Default(false) bool isLoadingAnswers,
    @Default([]) List<CategoryPracticeListening> categories,
    @Default([]) List<SessionListeningPractice> sessions,
    LessionDetailPracticeListening? currentLessonDetail,
    @Default({}) Map<int, String> userAnswers,
    @Default({}) Map<int, bool> checkedQuestions,
    int? currentLessonId,
    // Settings
    @Default(1) int autoReplayCount,
    @Default(3) int timeBetweenRepeat,
    @Default(16.0) double textSize,
    @Default(true) bool showNextWordHint,
    @Default(1.0) double playbackSpeed,
    // Audio state
    @Default(false) bool isPlaying,
    @Default(0) int currentQuestionIndex,
    @Default(0) int currentReplayCount,
  }) = _ListeningPracticeState;

  const ListeningPracticeState._();
}
