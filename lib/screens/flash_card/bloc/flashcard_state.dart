part of 'flashcard_bloc.dart';

@freezed
sealed class FlashcardState with _$FlashcardState {
  const factory FlashcardState({
    Failure? failure,
    @Default(false) bool isLoading,
    @Default(false) bool isUpdating,
    @Default([]) List<VocabularyModel> vocabularies,
    @Default(0) int total,
    String? selectedStatus,
    VocabularyModel? selectedVocabulary,
  }) = _FlashcardState;
}

