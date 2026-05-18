import 'package:json_annotation/json_annotation.dart';

enum IeltsTestType {
  @JsonValue('WRITING')
  writing,

  @JsonValue('READING')
  reading,

  @JsonValue('LISTENING')
  listening,

  @JsonValue('SPEAKING')
  speaking,

  @JsonValue(null)
  unknown,
}

extension IeltsTestTypeX on IeltsTestType {
  String get value {
    switch (this) {
      case IeltsTestType.writing:
        return 'WRITING';
      case IeltsTestType.reading:
        return 'READING';
      case IeltsTestType.listening:
        return 'LISTENING';
      case IeltsTestType.speaking:
        return 'SPEAKING';
      case IeltsTestType.unknown:
        return 'UNKNOWN';
    }
  }
}
