import 'dart:convert';

import 'package:ielts_learning/models/streak_model.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class StreakStorage {
  Future<void> saveStreakResponse(StreakResponse streakResponse);
  Future<StreakResponse?> getStreakResponse();
  Future<void> clearStreakData();
}

@LazySingleton(as: StreakStorage)
class StreakStorageImpl implements StreakStorage {
  final SharedPreferences _sharedPreferences;

  static const String _streakResponseKey = 'streak_response';
  static const String _streakTimestampKey = 'streak_response_timestamp';

  StreakStorageImpl(this._sharedPreferences);

  @override
  Future<void> saveStreakResponse(StreakResponse streakResponse) async {
    // Lưu dữ liệu streak
    await _sharedPreferences.setString(
      _streakResponseKey,
      jsonEncode(streakResponse.toJson()),
    );

    // Lưu timestamp hiện tại
    await _sharedPreferences.setInt(
      _streakTimestampKey,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  @override
  Future<StreakResponse?> getStreakResponse() async {
    final streakJson = _sharedPreferences.getString(_streakResponseKey);
    final timestamp = _sharedPreferences.getInt(_streakTimestampKey);

    if (streakJson == null || timestamp == null) {
      return null;
    }

    // Parse dữ liệu streak
    final streakResponse = StreakResponse.fromJson(jsonDecode(streakJson));

    // Kiểm tra xem có phải ngày mới không dựa trên nextCheckInDate hoặc lastCheckInDate
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    bool shouldUpdateCanCheckIn = false;

    // Kiểm tra dựa trên nextCheckInDate (ưu tiên)
    if (streakResponse.nextCheckInDate != null) {
      final nextCheckInDay = DateTime(
        streakResponse.nextCheckInDate!.year,
        streakResponse.nextCheckInDate!.month,
        streakResponse.nextCheckInDate!.day,
      );

      // Nếu hôm nay >= nextCheckInDate, có thể check-in
      if (today.isAtSameMomentAs(nextCheckInDay) ||
          today.isAfter(nextCheckInDay)) {
        shouldUpdateCanCheckIn = true;
      }
    }
    // Kiểm tra dựa trên lastCheckInDate (nếu không có nextCheckInDate)
    else if (streakResponse.lastCheckInDate != null) {
      final lastCheckInDay = DateTime(
        streakResponse.lastCheckInDate!.year,
        streakResponse.lastCheckInDate!.month,
        streakResponse.lastCheckInDate!.day,
      );

      // Nếu hôm nay khác với ngày check-in cuối, có thể check-in
      if (!today.isAtSameMomentAs(lastCheckInDay)) {
        shouldUpdateCanCheckIn = true;
      }
    }
    // Nếu không có cả hai, kiểm tra dựa trên timestamp
    else {
      final savedDate = DateTime.fromMillisecondsSinceEpoch(timestamp);
      final savedDay = DateTime(savedDate.year, savedDate.month, savedDate.day);

      if (!today.isAtSameMomentAs(savedDay)) {
        // Đã qua ngày mới, xóa dữ liệu cũ để fetch lại từ API
        await clearStreakData();
        return null;
      }
    }

    // Nếu cần cập nhật canCheckIn, cập nhật và lưu lại
    if (shouldUpdateCanCheckIn && !streakResponse.canCheckIn) {
      final updatedStreakResponse = StreakResponse(
        currentStreak: streakResponse.currentStreak,
        longestStreak: streakResponse.longestStreak,
        lastCheckInDate: streakResponse.lastCheckInDate,
        currentStreakStartDate: streakResponse.currentStreakStartDate,
        canCheckIn: true,
        nextCheckInDate: streakResponse.nextCheckInDate,
      );

      await saveStreakResponse(updatedStreakResponse);
      return updatedStreakResponse;
    }

    return streakResponse;
  }

  @override
  Future<void> clearStreakData() async {
    await _sharedPreferences.remove(_streakResponseKey);
    await _sharedPreferences.remove(_streakTimestampKey);
  }
}
