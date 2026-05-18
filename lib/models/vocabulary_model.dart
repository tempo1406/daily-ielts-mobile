import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ielts_learning/models/enums/vocabulary_type.dart';

part 'vocabulary_model.freezed.dart';
part 'vocabulary_model.g.dart';

@freezed
sealed class VocabularyDetails with _$VocabularyDetails {
  const factory VocabularyDetails({
    String? type,
    String? example,
    String? meaning,
    String? pronunciation,
    @Default([]) List<String> antonyms,
    @Default([]) List<String> synonyms,
    @Default([]) List<String> relatedWords,
  }) = _VocabularyDetails;

  const VocabularyDetails._();

  factory VocabularyDetails.fromJson(Map<String, dynamic> json) =>
      _$VocabularyDetailsFromJson(json);
}

@freezed
sealed class VocabularyModel with _$VocabularyModel {
  const factory VocabularyModel({
    required String id,
    required String keyword,
    required VocabularyDetails details,
    required VocabularyStatusEnum status,
    @Default(0) int masteryLevel,
    @Default(0) int correctCount,
    @Default(0) int wrongCount,
    DateTime? lastReviewedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _VocabularyModel;

  const VocabularyModel._();

  factory VocabularyModel.fromJson(Map<String, dynamic> json) =>
      _$VocabularyModelFromJson(json);

  // Helper methods
  bool get isLearning => status == VocabularyStatusEnum.learning;

  bool get isLearned => status == VocabularyStatusEnum.learned;

  double get accuracy {
    final total = correctCount + wrongCount;
    if (total == 0) return 0.0;
    return correctCount / total;
  }

  bool get hasBeenReviewed => lastReviewedAt != null;
}

@freezed
sealed class VocabularyResponse with _$VocabularyResponse {
  const factory VocabularyResponse({
    required List<VocabularyModel> data,
    required int total,
    required int page,
    required int limit,
  }) = _VocabularyResponse;

  const VocabularyResponse._();

  factory VocabularyResponse.fromJson(Map<String, dynamic> json) =>
      _$VocabularyResponseFromJson(json);

  // Helper methods
  bool get hasMore => (page * limit) < total;

  int get totalPages => (total / limit).ceil();

  bool get isFirstPage => page == 1;

  bool get isLastPage => page >= totalPages;
}
