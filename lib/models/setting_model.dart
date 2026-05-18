import 'package:freezed_annotation/freezed_annotation.dart';

part 'setting_model.freezed.dart';
part 'setting_model.g.dart';

@freezed
sealed class SettingPracticeListening with _$SettingPracticeListening {
  const factory SettingPracticeListening({
    @Default(1) int autoReplayCount,
    @Default(3) int timeBetweenRepeat,
    @Default(16.0) double textSize,
    @Default(true) bool showNextWordHint,
    @Default(null) String? preferredTranslationLanguage,
  }) = _SettingPracticeListening;

  factory SettingPracticeListening.fromJson(Map<String, dynamic> json) =>
      _$SettingPracticeListeningFromJson(json);
}
