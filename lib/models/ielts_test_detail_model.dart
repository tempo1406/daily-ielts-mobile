import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ielts_learning/models/enums/question_type.dart';

part 'ielts_test_detail_model.freezed.dart';
part 'ielts_test_detail_model.g.dart';

@freezed
sealed class IeltsTestDetail with _$IeltsTestDetail {
  const factory IeltsTestDetail({
    @Default('') String id,
    @Default('') String title,
    @Default('') String description,
    @Default(0) int duration,
    @Default([]) @JsonKey(fromJson: _questionsFromJson) List<Question> questions,
  }) = _IeltsTestDetail;

  factory IeltsTestDetail.fromJson(Map<String, dynamic> json) =>
      _$IeltsTestDetailFromJson(json);
}

// Custom converter for questions field to handle different API responses
List<Question> _questionsFromJson(dynamic json) {
  if (json == null) return [];
  if (json is List) {
    try {
      return (json as List<dynamic>)
          .map((e) => Question.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error parsing questions: $e');
      return [];
    }
  }
  // If it's a Map or other type, return empty list
  print('Warning: questions field is not a List, got: ${json.runtimeType}');
  return [];
}

@freezed
sealed class Question with _$Question {
  const factory Question({
    @Default('') String id,
    @Default('') String testId,
    @Default(0) int section,
    @Default(QuestionType.unknown) QuestionType questionType,
    required Content content,
    required CorrectAnswer correctAnswer,
    @Default(0) int points,
    @Default(0) int order,
  }) = _Question;

  factory Question.fromJson(Map<String, dynamic> json) =>
      _$QuestionFromJson(json);
}

@freezed
sealed class Content with _$Content {
  const factory Content({
    @Default([]) @JsonKey(fromJson: _stringListFromJson) List<String> images,
    @Default('') String prompt,
    @Default([]) @JsonKey(fromJson: _tablesFromJson) List<List<List<String>>> tables,
    @Default('') String audio_src,
    @Default('') String context_left,
    @Default('') String context_right,
    @Default([]) @JsonKey(fromJson: _stringListFromJson) List<String> options,
  }) = _Content;

  factory Content.fromJson(Map<String, dynamic> json) =>
      _$ContentFromJson(json);
}

// Custom converter for string list fields
List<String> _stringListFromJson(dynamic json) {
  if (json == null) return [];
  if (json is List) {
    try {
      return (json as List<dynamic>).map((e) => e.toString()).toList();
    } catch (e) {
      return [];
    }
  }
  return [];
}

// Custom converter for tables field to handle different API responses
List<List<List<String>>> _tablesFromJson(dynamic json) {
  if (json == null) return [];
  if (json is List) {
    try {
      return (json as List<dynamic>)
          .map((e) => (e as List<dynamic>)
              .map((e) => (e as List<dynamic>).map((e) => e.toString()).toList())
              .toList())
          .toList();
    } catch (e) {
      return [];
    }
  }

  return [];
}

@freezed
sealed class CorrectAnswer with _$CorrectAnswer {
  const factory CorrectAnswer({@Default('') String answer}) = _CorrectAnswer;

  factory CorrectAnswer.fromJson(Map<String, dynamic> json) =>
      _$CorrectAnswerFromJson(json);
}

@freezed
sealed class UserAnswer with _$UserAnswer {
  const factory UserAnswer({
    @Default('') String questionId,
    @Default('') String answer,
  }) = _UserAnswer;

  factory UserAnswer.fromJson(Map<String, dynamic> json) =>
      _$UserAnswerFromJson(json);
}

@freezed
sealed class SubmitExamData with _$SubmitExamData {
  const factory SubmitExamData({
    @Default('demo-user') String userId,
    @Default('') String testId,
    // @Default(IeltsTestType.unknown) IeltsTestType type,
    @Default([]) List<UserAnswer> answers,
  }) = _SubmitExamData;

  factory SubmitExamData.fromJson(Map<String, dynamic> json) =>
      _$SubmitExamDataFromJson(json);
}
