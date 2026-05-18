part of 'study_time_bloc.dart';

@freezed
sealed class StudyTimeEvent with _$StudyTimeEvent {
  const factory StudyTimeEvent.loadStudyTime() = _LoadStudyTime;

  const factory StudyTimeEvent.addStudyTime({
    required SkillType skill,
    required int minutes,
  }) = _AddStudyTime;

  const factory StudyTimeEvent.clearStudyTime() = _ClearStudyTime;
}
