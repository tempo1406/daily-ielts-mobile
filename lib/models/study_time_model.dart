import 'package:freezed_annotation/freezed_annotation.dart';

part 'study_time_model.freezed.dart';
part 'study_time_model.g.dart';

enum SkillType { listening, reading, writing, speaking }

@freezed
sealed class StudyTimeModel with _$StudyTimeModel {
  const factory StudyTimeModel({
    required String userId,
    @Default(0) int listeningMinutes,
    @Default(0) int readingMinutes,
    @Default(0) int writingMinutes,
    @Default(0) int speakingMinutes,
    DateTime? lastUpdated,
  }) = _StudyTimeModel;

  const StudyTimeModel._();

  factory StudyTimeModel.fromJson(Map<String, dynamic> json) =>
      _$StudyTimeModelFromJson(json);

  // Helper methods
  int get totalMinutes =>
      listeningMinutes + readingMinutes + writingMinutes + speakingMinutes;

  double get totalHours => totalMinutes / 60;

  int getMinutesForSkill(SkillType skill) {
    switch (skill) {
      case SkillType.listening:
        return listeningMinutes;
      case SkillType.reading:
        return readingMinutes;
      case SkillType.writing:
        return writingMinutes;
      case SkillType.speaking:
        return speakingMinutes;
    }
  }

  double getHoursForSkill(SkillType skill) {
    return getMinutesForSkill(skill) / 60;
  }

  // Copy with updated skill time
  StudyTimeModel addTimeToSkill(SkillType skill, int minutes) {
    switch (skill) {
      case SkillType.listening:
        return copyWith(
          listeningMinutes: listeningMinutes + minutes,
          lastUpdated: DateTime.now(),
        );
      case SkillType.reading:
        return copyWith(
          readingMinutes: readingMinutes + minutes,
          lastUpdated: DateTime.now(),
        );
      case SkillType.writing:
        return copyWith(
          writingMinutes: writingMinutes + minutes,
          lastUpdated: DateTime.now(),
        );
      case SkillType.speaking:
        return copyWith(
          speakingMinutes: speakingMinutes + minutes,
          lastUpdated: DateTime.now(),
        );
    }
  }
}

@freezed
sealed class WeeklyStudyTime with _$WeeklyStudyTime {
  const factory WeeklyStudyTime({
    required String userId,
    @Default([]) List<int> weeklyMinutes, // 7 days: Mon-Sun
    DateTime? weekStartDate,
  }) = _WeeklyStudyTime;

  const WeeklyStudyTime._();

  factory WeeklyStudyTime.fromJson(Map<String, dynamic> json) =>
      _$WeeklyStudyTimeFromJson(json);

  int get totalWeeklyMinutes =>
      weeklyMinutes.fold(0, (sum, minutes) => sum + minutes);

  double get totalWeeklyHours => totalWeeklyMinutes / 60;

  // Check if current week
  bool get isCurrentWeek {
    if (weekStartDate == null) return false;
    final now = DateTime.now();
    final currentWeekStart = _getWeekStartDate(now);
    return weekStartDate!.isAtSameMomentAs(currentWeekStart);
  }

  DateTime _getWeekStartDate(DateTime date) {
    final weekday = date.weekday;
    return DateTime(
      date.year,
      date.month,
      date.day,
    ).subtract(Duration(days: weekday - 1));
  }
}
