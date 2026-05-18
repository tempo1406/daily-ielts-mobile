import 'package:json_annotation/json_annotation.dart';

enum QuestionListeningType {
  @JsonValue('free')
  free,

  @JsonValue('premium')
  premium,

  @JsonValue(null)
  unknown,
}

extension QuestionListeningTypeX on QuestionListeningType {
  String get value {
    switch (this) {
      case QuestionListeningType.free:
        return 'FREE';
      case QuestionListeningType.premium:
        return 'PREMIUM';
      case QuestionListeningType.unknown:
        return 'UNKNOWN';
    }
  }
}
