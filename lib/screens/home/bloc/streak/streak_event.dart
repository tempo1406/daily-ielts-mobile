part of 'streak_bloc.dart';

@freezed
sealed class StreakEvent with _$StreakEvent {
  const factory StreakEvent.getStreak() = _GetStreak;
  const factory StreakEvent.checkIn() = _CheckIn;
  const factory StreakEvent.clearStreakData() = _ClearStreakData;
}
