part of 'ielts_bloc.dart';

@freezed
sealed class IeltsEvent with _$IeltsEvent {
  const factory IeltsEvent.getAllIeltsExam() = _GetAllIeltsExam;
  const factory IeltsEvent.getCurrentIeltsExamByType(IeltsTestType type) =
      _GetCurrentIeltsExamByType;
  const factory IeltsEvent.getCurrentIeltsExamDetailByIdAndType(
    String id,
    IeltsTestType type,
  ) = _GetCurrentIeltsExamDetailByIdAndType;

  // Navigation events
  const factory IeltsEvent.goToQuestion(int questionIndex) = _GoToQuestion;
  const factory IeltsEvent.goToSection(int section) = _GoToSection;
  const factory IeltsEvent.updateAnswer(int questionIndex, String answer) =
      _UpdateAnswer;

  // Test submit
  const factory IeltsEvent.submitTest(
    String id,
    IeltsTestType type,
    List<UserAnswer> userAnswers,
  ) = _SubmitTest;

  // Clear answers when exiting test
  const factory IeltsEvent.clearAnswers() = _ClearAnswers;
}
