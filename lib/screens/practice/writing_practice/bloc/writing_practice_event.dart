part of 'writing_practice_bloc.dart';

@freezed
sealed class WritingPracticeEvent with _$WritingPracticeEvent {
  const factory WritingPracticeEvent.getCategories({
    required String type,
    required String level,
    String? category,
    @Default(false) bool forceRefresh,
  }) = _GetCategories;

  const factory WritingPracticeEvent.getExercises({
    required int categoryId,
    @Default(false) bool forceRefresh,
  }) = _GetExercises;

  const factory WritingPracticeEvent.getExerciseDetail({
    required int exerciseId,
    @Default(false) bool forceRefresh,
  }) = _GetExerciseDetail;

  const factory WritingPracticeEvent.getHints({
    required int exerciseId,
    required int segmentIndex,
  }) = _GetHints;

  const factory WritingPracticeEvent.goToSegment(int segmentIndex) =
      _GoToSegment;

  const factory WritingPracticeEvent.nextSegment() = _NextSegment;

  const factory WritingPracticeEvent.previousSegment() = _PreviousSegment;

  const factory WritingPracticeEvent.updateTranslation(String translation) =
      _UpdateTranslation;

  const factory WritingPracticeEvent.loadDraft({
    required int exerciseId,
    required int segmentIndex,
  }) = _LoadDraft;

  const factory WritingPracticeEvent.saveDraft({
    required int exerciseId,
    required int segmentIndex,
    required String translation,
  }) = _SaveDraft;

  const factory WritingPracticeEvent.submitSegment({
    required int exerciseId,
    required int segmentIndex,
    required String userAnswer,
  }) = _SubmitSegment;

  const factory WritingPracticeEvent.toggleVocabularyPanel() =
      _ToggleVocabularyPanel;

  const factory WritingPracticeEvent.selectVocabulary(
    WritingVocabulary vocabulary,
  ) = _SelectVocabulary;

  const factory WritingPracticeEvent.clearExercise() = _ClearExercise;

  const factory WritingPracticeEvent.clearAllCache() = _ClearAllCache;
}
