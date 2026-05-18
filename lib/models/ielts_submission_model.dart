import 'package:freezed_annotation/freezed_annotation.dart';

part 'ielts_submission_model.freezed.dart';
part 'ielts_submission_model.g.dart';

class ImageInfoListConverter
    implements JsonConverter<List<ImageInfo>, dynamic> {
  const ImageInfoListConverter();

  @override
  List<ImageInfo> fromJson(dynamic json) {
    if (json is List) {
      return json.map((e) {
        if (e is String) {
          return ImageInfo(src: e);
        } else if (e is Map<String, dynamic>) {
          return ImageInfo.fromJson(e);
        } else {
          return const ImageInfo(src: '');
        }
      }).toList();
    }
    return [];
  }

  @override
  dynamic toJson(List<ImageInfo> object) => object.map((e) => e.src).toList();
}

@freezed
sealed class SubmissionResponse with _$SubmissionResponse {
  const factory SubmissionResponse({
    required String id,
    required int score,
    required int maxScore,
    required double bandScore,
    required double percentage,
    required String message,
  }) = _SubmissionResponse;

  factory SubmissionResponse.fromJson(Map<String, dynamic> json) =>
      _$SubmissionResponseFromJson(json);
}

@freezed
sealed class SubmissionDetail with _$SubmissionDetail {
  const factory SubmissionDetail({
    required String id,
    required String userId,
    required UserInfo user,
    required String testId,
    required TestInfo test,
    required String status,
    required String startedAt,
    String? completedAt,
    int? timeSpent,
    required int score,
    int? readingScore,
    int? listeningScore,
    int? writingScore,
    int? speakingScore,
    double? readingBand,
    double? listeningBand,
    double? writingBand,
    required DetailedResult detailedResult,
    required List<QuestionResult> questionResults,
    required int totalQuestions,
    required int answeredQuestions,
    required int correctAnswers,
    required double percentage,
  }) = _SubmissionDetail;

  factory SubmissionDetail.fromJson(Map<String, dynamic> json) =>
      _$SubmissionDetailFromJson(json);
}

@freezed
sealed class UserInfo with _$UserInfo {
  const factory UserInfo({
    required String id,
    required String name,
    required String email,
  }) = _UserInfo;

  factory UserInfo.fromJson(Map<String, dynamic> json) =>
      _$UserInfoFromJson(json);
}

@freezed
sealed class TestInfo with _$TestInfo {
  const factory TestInfo({
    required String id,
    required String title,
    required String type,
    required String subType,
    required int duration,
    required String difficulty,
  }) = _TestInfo;

  factory TestInfo.fromJson(Map<String, dynamic> json) =>
      _$TestInfoFromJson(json);
}

@freezed
sealed class DetailedResult with _$DetailedResult {
  const factory DetailedResult({
    int? score,
    int? maxScore,
    double? percentage,
    double? bandScore,
    List<QuestionResultItem>? questionResults,
    List<SectionScore>? sectionScores,
    WritingScores? writingScores,
  }) = _DetailedResult;

  factory DetailedResult.fromJson(Map<String, dynamic> json) =>
      _$DetailedResultFromJson(json);
}

@freezed
sealed class WritingScores with _$WritingScores {
  const factory WritingScores({
    WritingTaskScore? task1,
    WritingTaskScore? task2,
    WritingOverallScore? overall,
  }) = _WritingScores;

  factory WritingScores.fromJson(Map<String, dynamic> json) =>
      _$WritingScoresFromJson(json);
}

@freezed
sealed class WritingTaskScore with _$WritingTaskScore {
  const factory WritingTaskScore({
    int? score,
    WritingTaskScoreCriteria? criteria,
    String? feedback,
    DetailedFeedback? detailedFeedback,
  }) = _WritingTaskScore;

  factory WritingTaskScore.fromJson(Map<String, dynamic> json) =>
      _$WritingTaskScoreFromJson(json);
}

@freezed
sealed class WritingTaskScoreCriteria with _$WritingTaskScoreCriteria {
  const factory WritingTaskScoreCriteria({
    int? lexicalResource,
    int? taskAchievement,
    int? taskResponse,
    int? grammaticalRange,
    int? coherenceCohesion,
  }) = _WritingTaskScoreCriteria;

  factory WritingTaskScoreCriteria.fromJson(Map<String, dynamic> json) =>
      _$WritingTaskScoreCriteriaFromJson(json);
}

@freezed
sealed class DetailedFeedback with _$DetailedFeedback {
  const factory DetailedFeedback({
    Examples? examples,
    @Default([]) List<String> strengths,
    @Default([]) List<String> weaknesses,
    @Default([]) List<String> improvementSuggestions,
  }) = _DetailedFeedback;

  factory DetailedFeedback.fromJson(Map<String, dynamic> json) =>
      _$DetailedFeedbackFromJson(json);
}

@freezed
sealed class Examples with _$Examples {
  const factory Examples({String? good, String? needsImprovement}) = _Examples;

  factory Examples.fromJson(Map<String, dynamic> json) =>
      _$ExamplesFromJson(json);
}

@freezed
sealed class WritingOverallScore with _$WritingOverallScore {
  const factory WritingOverallScore({int? score, String? feedback}) =
      _WritingOverallScore;

  factory WritingOverallScore.fromJson(Map<String, dynamic> json) =>
      _$WritingOverallScoreFromJson(json);
}

@freezed
sealed class QuestionResultItem with _$QuestionResultItem {
  const factory QuestionResultItem({
    required String questionId,
    String? userAnswer,
    CorrectAnswerInfo? correctAnswer,
    required bool isCorrect,
    required int score,
    required int maxScore,
    String? feedback,
  }) = _QuestionResultItem;

  factory QuestionResultItem.fromJson(Map<String, dynamic> json) =>
      _$QuestionResultItemFromJson(json);
}

@freezed
sealed class CorrectAnswerInfo with _$CorrectAnswerInfo {
  const factory CorrectAnswerInfo({String? answer}) = _CorrectAnswerInfo;

  factory CorrectAnswerInfo.fromJson(Map<String, dynamic> json) =>
      _$CorrectAnswerInfoFromJson(json);
}

@freezed
sealed class SectionScore with _$SectionScore {
  const factory SectionScore({
    required int section,
    required int score,
    required int maxScore,
    required double percentage,
  }) = _SectionScore;

  factory SectionScore.fromJson(Map<String, dynamic> json) =>
      _$SectionScoreFromJson(json);
}

@freezed
sealed class QuestionResult with _$QuestionResult {
  const factory QuestionResult({
    required String questionId,
    required QuestionInfo question,
    String? userAnswer,
    required bool isCorrect,
    required int score,
    int? timeSpent,
  }) = _QuestionResult;

  factory QuestionResult.fromJson(Map<String, dynamic> json) =>
      _$QuestionResultFromJson(json);
}

@freezed
sealed class QuestionInfo with _$QuestionInfo {
  const factory QuestionInfo({
    required String id,
    required int section,
    required int order,
    required String questionType,
    required QuestionContent content,
    required CorrectAnswerInfo correctAnswer,
    required int points,
  }) = _QuestionInfo;

  factory QuestionInfo.fromJson(Map<String, dynamic> json) =>
      _$QuestionInfoFromJson(json);
}

@freezed
sealed class QuestionContent with _$QuestionContent {
  const factory QuestionContent({
    @ImageInfoListConverter() @Default([]) List<ImageInfo> images,
    @Default('') String prompt,
    @Default([]) List<dynamic> tables,
    String? context_left,
    String? context_right,
  }) = _QuestionContent;

  factory QuestionContent.fromJson(Map<String, dynamic> json) =>
      _$QuestionContentFromJson(json);
}

@freezed
sealed class ImageInfo with _$ImageInfo {
  const factory ImageInfo({@Default('') String src}) = _ImageInfo;

  factory ImageInfo.fromJson(Map<String, dynamic> json) =>
      _$ImageInfoFromJson(json);
}
