import 'package:freezed_annotation/freezed_annotation.dart';
import '../helpers/enums/writing_practice_enum.dart';

part 'writing_practice_model.freezed.dart';
part 'writing_practice_model.g.dart';

// ============================================================================
// API Response Models (New)
// ============================================================================

/// Category Model
@freezed
sealed class WritingCategory with _$WritingCategory {
  const factory WritingCategory({
    @Default(0) int id,
    @Default('') String type,
    @Default('') String level,
    @Default('') String category,
    @Default('') String title,
    @Default(0) int totalExercises,
    @Default(0) int completedExercises,
    @Default(0.0) double progress,
  }) = _WritingCategory;

  factory WritingCategory.fromJson(Map<String, dynamic> json) =>
      _$WritingCategoryFromJson(json);
}

/// Exercise List Item
@freezed
sealed class WritingExerciseListItem with _$WritingExerciseListItem {
  const factory WritingExerciseListItem({
    @Default(0) int id,
    @Default('') String title,
    @Default('') String description,
    @Default(0) int attemptCount,
    @Default('') String status,
    @Default(0) int totalSegments,
    @Default(0) int completedSegments,
    String? additionalInfo,
    @Default('') String timestamp,
  }) = _WritingExerciseListItem;

  factory WritingExerciseListItem.fromJson(Map<String, dynamic> json) =>
      _$WritingExerciseListItemFromJson(json);
}

/// Exercise Detail
@freezed
sealed class WritingExerciseDetail with _$WritingExerciseDetail {
  const factory WritingExerciseDetail({
    @Default(0) int id,
    @Default('') String title,
    String? chartUrl,
    required WritingContent content,
    @Default([]) List<String> segments,
    @Default([]) List<WritingVocabulary> vocabs,
    required WritingUserProgress userProgress,
  }) = _WritingExerciseDetail;

  factory WritingExerciseDetail.fromJson(Map<String, dynamic> json) =>
      _$WritingExerciseDetailFromJson(json);
}

/// Writing Content Model
@freezed
sealed class WritingContent with _$WritingContent {
  const factory WritingContent({
    @Default('') String paragraph,
    String? translation,
  }) = _WritingContent;

  factory WritingContent.fromJson(Map<String, dynamic> json) =>
      _$WritingContentFromJson(json);
}

/// Writing User Progress Model
@freezed
sealed class WritingUserProgress with _$WritingUserProgress {
  const factory WritingUserProgress({
    @Default(0) int currentSegmentIndex,
    @Default([]) List<int> completedSegments,
    @Default(0) int totalScore,
    @Default('') String status,
  }) = _WritingUserProgress;

  factory WritingUserProgress.fromJson(Map<String, dynamic> json) =>
      _$WritingUserProgressFromJson(json);
}

/// Writing Vocabulary Model
@freezed
sealed class WritingVocabulary with _$WritingVocabulary {
  const factory WritingVocabulary({
    @Default(0) int id,
    @Default('') String keyword,
    @Default('') String type,
    required VocabularyDetails details,
    String? status,
    @Default('') String example,
  }) = _WritingVocabulary;

  factory WritingVocabulary.fromJson(Map<String, dynamic> json) =>
      _$WritingVocabularyFromJson(json);
}

/// Vocabulary Details Model
@freezed
sealed class VocabularyDetails with _$VocabularyDetails {
  const factory VocabularyDetails({
    @Default('') String meaning,
    @Default('') String pronunciation,
  }) = _VocabularyDetails;

  factory VocabularyDetails.fromJson(Map<String, dynamic> json) =>
      _$VocabularyDetailsFromJson(json);
}

/// Hints Response
@freezed
sealed class WritingHintsResponse with _$WritingHintsResponse {
  const factory WritingHintsResponse({
    @Default([]) List<WritingVocabulary> hints,
    @Default('') String segment,
  }) = _WritingHintsResponse;

  factory WritingHintsResponse.fromJson(Map<String, dynamic> json) =>
      _$WritingHintsResponseFromJson(json);
}

/// Submit Response
@freezed
sealed class WritingSubmitResponse with _$WritingSubmitResponse {
  const factory WritingSubmitResponse({
    @Default(false) bool isCorrect,
    @Default(0.0) double accuracy,
    required WritingFeedbackDetail feedback,
    @Default(0) int pointsEarned,
    @Default(0) int creditsUsed,
    @Default(0) int nextSegmentIndex,
    @Default(false) bool isExerciseCompleted,
  }) = _WritingSubmitResponse;

  factory WritingSubmitResponse.fromJson(Map<String, dynamic> json) =>
      _$WritingSubmitResponseFromJson(json);
}

/// Writing Feedback Detail Model
@freezed
sealed class WritingFeedbackDetail with _$WritingFeedbackDetail {
  const factory WritingFeedbackDetail({
    @Default(false) bool isCorrect,
    @Default(0.0) double accuracy,
    @Default([]) List<dynamic> errors,
    @Default([]) List<dynamic> highlights,
    @Default('') String correctedSentence,
    @Default('') String suggestionSentence,
    @Default('') String overallFeedback,
  }) = _WritingFeedbackDetail;

  factory WritingFeedbackDetail.fromJson(Map<String, dynamic> json) =>
      _$WritingFeedbackDetailFromJson(json);
}

// ============================================================================
// UI Models (Existing - for mock data and UI state)
// ============================================================================

/// Writing Exercise Model
@freezed
sealed class WritingExercise with _$WritingExercise {
  const factory WritingExercise({
    @Default('') String id,
    @Default('') String title,
    @Default('') String vietnameseText,
    @Default([]) List<Sentence> sentences,
    @Default(ExerciseTopic.all) ExerciseTopic topic,
    @Default(ExerciseStatus.notStarted) ExerciseStatus status,
    @Default(0) int attempts,
    @Default('') String createdAt,
  }) = _WritingExercise;

  factory WritingExercise.fromJson(Map<String, dynamic> json) =>
      _$WritingExerciseFromJson(json);
}

/// Sentence Model
@freezed
sealed class Sentence with _$Sentence {
  const factory Sentence({
    @Default(0) int index,
    @Default('') String vietnameseText,
    @Default('') String correctEnglishText,
    String? userTranslation,
    bool? isCorrect,
    double? accuracy,
    SentenceFeedback? feedback,
  }) = _Sentence;

  factory Sentence.fromJson(Map<String, dynamic> json) =>
      _$SentenceFromJson(json);
}

/// Sentence Feedback Model
@freezed
sealed class SentenceFeedback with _$SentenceFeedback {
  const factory SentenceFeedback({
    @Default(false) bool isCorrect,
    @Default(0.0) double accuracy,
    String? message,
    @Default([]) List<WordSuggestion>? suggestions,
    String? correctedSentence,
    String? suggestionSentence,
  }) = _SentenceFeedback;

  factory SentenceFeedback.fromJson(Map<String, dynamic> json) =>
      _$SentenceFeedbackFromJson(json);
}

/// Word Suggestion Model
@freezed
sealed class WordSuggestion with _$WordSuggestion {
  const factory WordSuggestion({
    @Default('') String type, // grammar, vocabulary, spelling, etc.
    @Default('') String wrongWord, // position from API
    @Default('') String correctWord, // suggestion from API
    String? explanation, // description from API
  }) = _WordSuggestion;

  factory WordSuggestion.fromJson(Map<String, dynamic> json) =>
      _$WordSuggestionFromJson(json);
}

/// Vocabulary Item Model (for UI - backward compatible)
@freezed
sealed class VocabularyItem with _$VocabularyItem {
  const factory VocabularyItem({
    @Default('') String word,
    @Default('') String type, // "Word" or "Noun phrase"
    @Default('') String meaning,
    @Default('') String example,
    String? pronunciation, // Phonetic pronunciation
    @Default(false) bool isAddedToList,
  }) = _VocabularyItem;

  factory VocabularyItem.fromJson(Map<String, dynamic> json) =>
      _$VocabularyItemFromJson(json);
}

/// Hint Model
@freezed
sealed class HintItem with _$HintItem {
  const factory HintItem({
    @Default('') String phrase,
    @Default('') String type,
    @Default('') String meaning,
    @Default('') String example,
    String? pronunciation,
  }) = _HintItem;

  factory HintItem.fromJson(Map<String, dynamic> json) =>
      _$HintItemFromJson(json);
}

/// User Progress Model
@freezed
sealed class UserProgress with _$UserProgress {
  const factory UserProgress({
    @Default(0) int credits,
    @Default(0) int points,
    @Default(0) int dayStreak,
    @Default([]) List<String> achievements,
  }) = _UserProgress;

  factory UserProgress.fromJson(Map<String, dynamic> json) =>
      _$UserProgressFromJson(json);
}
