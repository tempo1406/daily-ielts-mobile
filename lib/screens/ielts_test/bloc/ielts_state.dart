part of 'ielts_bloc.dart';

@freezed
sealed class IeltsState with _$IeltsState {
  const factory IeltsState({
    Failure? failure,
    @Default(false) bool isLoading,
    @Default(false) bool isTestStarted,
    @Default(false) bool isTestSubmitting,
    @Default(false) bool isTestSubmitted,

    // section and question tracking
    @Default(1) int currentSection,
    @Default(0) int currentQuestionIndex,
    @Default([]) List<ExamIelts> allExamsIelts,

    // current exam being taken
    @Default([]) List<ExamIelts> examIeltsCurrent,
    @Default(null) IeltsTestDetail? examIeltsCurrentDetail,
    @Default([]) List<Question> questions,
    @Default(null) Question? currentQuestions,
    @Default([]) List<UserAnswer> userAnswers,

    // submission result
    @Default(null) SubmissionDetail? submissionDetail,

    // time related
    DateTime? testStartTime,
    DateTime? testEndTime,
  }) = _IeltsState;

  const IeltsState._();
}
