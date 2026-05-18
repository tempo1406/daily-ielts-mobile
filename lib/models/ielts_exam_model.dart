import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ielts_learning/models/enums/ielts_test_type.dart';

part 'ielts_exam_model.freezed.dart';
part 'ielts_exam_model.g.dart';

@freezed
sealed class ExamIelts with _$ExamIelts {
  const factory ExamIelts({
    @Default('') String id,
    @Default('') String title,
    @Default('') String description,
    @Default(IeltsTestType.unknown) IeltsTestType type,
    @Default(0) int sections,
    @Default(0) int questions,
    @Default(0) int duration,
    @Default(false) bool isActive,
  }) = _ExamIelts;

  factory ExamIelts.fromJson(Map<String, dynamic> json) =>
      _$ExamIeltsFromJson(json);
}
