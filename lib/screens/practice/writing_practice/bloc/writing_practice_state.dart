part of 'writing_practice_bloc.dart';

@freezed
sealed class WritingPracticeState with _$WritingPracticeState {
  const factory WritingPracticeState({
    Failure? failure,
    @Default(false) bool isLoading,
    @Default(false) bool isSubmitting,
    @Default([]) List<WritingCategory> categories,
    @Default([]) List<WritingExerciseListItem> exercises,
    WritingExerciseDetail? currentExercise,
    @Default(0) int currentSegmentIndex,
    String? currentSegment,
    @Default('') String currentTranslation,
    @Default({}) Map<int, String> segmentDrafts,
    @Default([]) List<WritingVocabulary> currentHints,
    @Default(false) bool isVocabularyPanelOpen,
    WritingVocabulary? selectedVocabulary,
    WritingSubmitResponse? lastSubmitResponse,
    @Default(false) bool isSegmentCompleted,
    @Default(0) int totalSegments,
    @Default(0) int completedSegments,
    @Default(0.0) double overallProgress,
  }) = _WritingPracticeState;

  const WritingPracticeState._();

  bool get isLastSegment => currentSegmentIndex >= totalSegments - 1;

  bool get isFirstSegment => currentSegmentIndex == 0;

  bool get hasExercise => currentExercise != null;

  bool get hasHints => currentHints.isNotEmpty;

  bool get hasTranslation => currentTranslation.isNotEmpty;

  int get currentSegmentNumber => currentSegmentIndex + 1;
}
