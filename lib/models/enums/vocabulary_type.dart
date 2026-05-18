import 'package:json_annotation/json_annotation.dart';

enum VocabularyStatusEnum {
  @JsonValue('all')
  all,
  @JsonValue('learning')
  learning,
  @JsonValue('learned')
  learned,
}

extension VocabularyStatusEnumX on VocabularyStatusEnum {
  String get value {
    switch (this) {
      case VocabularyStatusEnum.all:
        return 'all';
      case VocabularyStatusEnum.learning:
        return 'learning';
      case VocabularyStatusEnum.learned:
        return 'learned';
    }
  }
}
