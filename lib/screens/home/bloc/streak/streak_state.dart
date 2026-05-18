part of 'streak_bloc.dart';

@freezed
sealed class StreakState with _$StreakState {
  const factory StreakState({
    Failure? failure,
    @Default(false) bool isLoading,
    @Default(false) bool isCheckingIn,
    StreakResponse? streakResponse,
    CheckInResponse? checkInResponse,
  }) = _StreakState;
}
