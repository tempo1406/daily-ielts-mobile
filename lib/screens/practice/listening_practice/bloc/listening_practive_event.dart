part of 'listening_practive_bloc.dart';

@freezed
sealed class ListeningPracticeEvent with _$ListeningPracticeEvent {
  const factory ListeningPracticeEvent.getCategories() = _GetCategories;
  const factory ListeningPracticeEvent.getSessions(int categoryId) =
      _GetSessions;
  const factory ListeningPracticeEvent.getLessonDetails(int lessonId) =
      _GetLessonDetails;
  const factory ListeningPracticeEvent.submitAnswer(
    SubmitPracticeListening body,
  ) = _SubmitAnswer;
  const factory ListeningPracticeEvent.updateAnswer({
    required int questionId,
    required String answer,
  }) = _UpdateAnswer;
  const factory ListeningPracticeEvent.checkAnswer(int questionId) =
      _CheckAnswer;
  const factory ListeningPracticeEvent.clearAnswer(int questionId) =
      _ClearAnswer;

  // Settings events
  const factory ListeningPracticeEvent.loadSettings() = _LoadSettings;
  const factory ListeningPracticeEvent.updateAutoReplayCount(int count) =
      _UpdateAutoReplayCount;
  const factory ListeningPracticeEvent.updateTimeBetweenRepeat(int seconds) =
      _UpdateTimeBetweenRepeat;
  const factory ListeningPracticeEvent.updateTextSize(double size) =
      _UpdateTextSize;
  const factory ListeningPracticeEvent.updateShowNextWordHint(bool show) =
      _UpdateShowNextWordHint;
  const factory ListeningPracticeEvent.updatePlaybackSpeed(double speed) =
      _UpdatePlaybackSpeed;

  // Audio events
  const factory ListeningPracticeEvent.playAudio() = _PlayAudio;
  const factory ListeningPracticeEvent.pauseAudio() = _PauseAudio;
  const factory ListeningPracticeEvent.seekAudio(Duration position) =
      _SeekAudio;
  const factory ListeningPracticeEvent.setAudioPlaying(bool isPlaying) =
      _SetAudioPlaying;
  const factory ListeningPracticeEvent.audioCompleted() = _AudioCompleted;

  // Question navigation
  const factory ListeningPracticeEvent.goToQuestion(int index) = _GoToQuestion;
}
