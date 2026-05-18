import 'package:json_annotation/json_annotation.dart';

enum QuestionType {
  @JsonValue('SHORT_ANSWER')
  shortAnswer,

  @JsonValue('CHOICE')
  choice,

  @JsonValue('MULTIPLE_CHOICE')
  multipleChoice,

  @JsonValue('TRUE_FALSE_NOT_GIVEN')
  trueFalseNotGiven,

  @JsonValue('TEXT')
  text,

  @JsonValue('TASK_1_ACADEMIC')
  task1Academic,

  @JsonValue('TASK_2_ACADEMIC')
  task2Academic,

  @JsonValue(null)
  unknown,
}
