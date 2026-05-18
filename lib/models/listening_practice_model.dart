import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ielts_learning/models/enums/practice_listening_type.dart';

part 'listening_practice_model.freezed.dart';
part 'listening_practice_model.g.dart';

@freezed
sealed class CategoryPracticeListening with _$CategoryPracticeListening {
  const factory CategoryPracticeListening({
    @Default(0) int id,
    @Default('') String title,
    @Default(0) double progressCategory,
    @Default('') String imageUrl,
    @Default('') String level,
    @Default(0) int totalLessons,
  }) = _CategoryPracticeListening;

  factory CategoryPracticeListening.fromJson(Map<String, dynamic> json) =>
      _$CategoryPracticeListeningFromJson(json);
}

@freezed
sealed class QuestionPracticeListening with _$QuestionPracticeListening {
  const factory QuestionPracticeListening({
    @Default(0) int id,
    @Default('') String content,
    @Default('') String defaultInput,
    @Default([]) List<String> hints,
    @Default(QuestionListeningType.unknown) QuestionListeningType? contentType,
    @Default("") String timeStart,
    @Default("") String timeEnd,
    @Default(false) bool isAnswered,
  }) = _QuestionPracticeListening;

  factory QuestionPracticeListening.fromJson(Map<String, dynamic> json) =>
      _$QuestionPracticeListeningFromJson(json);
}

@freezed
sealed class LessionDetailPracticeListening
    with _$LessionDetailPracticeListening {
  const factory LessionDetailPracticeListening({
    @Default(0) int id,
    @Default(false) bool isVideo,
    @Default('') String fullAudioUrl,
    @Default([]) List<String> fullTranscription,
    @Default([]) List<QuestionPracticeListening> questionsListening,
  }) = _LessionDetailPracticeListening;

  factory LessionDetailPracticeListening.fromJson(Map<String, dynamic> json) =>
      _$LessionDetailPracticeListeningFromJson(json);
}

@freezed
sealed class LessonListeningPractice with _$LessonListeningPractice {
  const factory LessonListeningPractice({
    @Default(0) int id,
    @Default('') String title,
    @Default(0) double progressLesson,
    @Default(LessionDetailPracticeListening())
    // TODO: Fix this
    LessionDetailPracticeListening lessonDetailListening,
  }) = _LessonListeningPractice;

  factory LessonListeningPractice.fromJson(Map<String, dynamic> json) =>
      _$LessonListeningPracticeFromJson(json);
}

@freezed
sealed class SessionListeningPractice with _$SessionListeningPractice {
  const factory SessionListeningPractice({
    @Default(0) int id,
    @Default('') String title,
    @Default(0) double progressSession,
    @Default(CategoryPracticeListening())
    CategoryPracticeListening categoryListening,
    @Default([]) List<LessonListeningPractice> lessonsListening,
  }) = _SessionListeningPractice;

  factory SessionListeningPractice.fromJson(Map<String, dynamic> json) =>
      _$SessionListeningPracticeFromJson(json);
}

@freezed
sealed class SubmitPracticeListening with _$SubmitPracticeListening {
  const factory SubmitPracticeListening({
    @Default(0) int questionId,
    @Default(0) int categoryId,
    @Default(0) int sessionId,
    @Default(0) int lessonId,
  }) = _SubmitPracticeListening;

  factory SubmitPracticeListening.fromJson(Map<String, dynamic> json) =>
      _$SubmitPracticeListeningFromJson(json);
}
