part of 'study_time_bloc.dart';

@freezed
sealed class StudyTimeState with _$StudyTimeState {
  const factory StudyTimeState({
    @Default(false) bool isLoading,
    StudyTimeModel? studyTime,
    WeeklyStudyTime? weeklyStudyTime,
    String? errorMessage,
  }) = _StudyTimeState;
}
