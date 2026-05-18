part of 'flashcard_bloc.dart';

@freezed
sealed class FlashcardEvent with _$FlashcardEvent {
  const factory FlashcardEvent.loadVocabularies() = _LoadVocabularies;
  const factory FlashcardEvent.refreshVocabularies() = _RefreshVocabularies;
  const factory FlashcardEvent.filterByStatus({
    required VocabularyStatusEnum? status,
  }) = _FilterByStatus;
  const factory FlashcardEvent.updateVocabularyStatus(
    String id,
    VocabularyStatusEnum status,
  ) = _UpdateVocabularyStatus;
  const factory FlashcardEvent.selectVocabulary(VocabularyModel? vocabulary) =
      _SelectVocabulary;
}
