import 'package:freezed_annotation/freezed_annotation.dart';

part 'streak_model.freezed.dart';
part 'streak_model.g.dart';

@freezed
sealed class CheckInResponse with _$CheckInResponse {
  const factory CheckInResponse({
    required String message,
    required int currentStreak,
    required int longestStreak,
    required DateTime checkInDate,
    required bool isNewStreak,
    required bool isNewRecord,
  }) = _CheckInResponse;

  factory CheckInResponse.fromJson(Map<String, dynamic> json) =>
      _$CheckInResponseFromJson(json);
}

@freezed
sealed class StreakResponse with _$StreakResponse {
  const factory StreakResponse({
    required int currentStreak,
    required int longestStreak,
    DateTime? lastCheckInDate,
    DateTime? currentStreakStartDate,
    required bool canCheckIn,
    DateTime? nextCheckInDate,
  }) = _StreakResponse;

  factory StreakResponse.fromJson(Map<String, dynamic> json) =>
      _$StreakResponseFromJson(json);
}
