import 'package:ielts_learning/core/base/api_response.dart';
import 'package:ielts_learning/data/sources/locals/streak_storage.dart';
import 'package:ielts_learning/data/sources/remotes/streak_remote.dart';
import 'package:ielts_learning/models/streak_model.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

abstract interface class StreakRepository {
  Future<ApiResponse<StreakResponse>> getStreak();
  Future<ApiResponse<CheckInResponse>> checkIn();
}

@LazySingleton(as: StreakRepository)
class StreakRepositoryImpl implements StreakRepository {
  final StreakRemote _streakRemote;
  final StreakStorage _streakStorage;
  final Logger _logger;

  StreakRepositoryImpl(this._streakRemote, this._streakStorage, this._logger);

  @override
  Future<ApiResponse<StreakResponse>> getStreak() async {
    try {
      StreakResponse response;

      // Lấy local data (nếu qua ngày mới, getStreakResponse sẽ tự động cập nhật canCheckIn)
      final localStreak = await _streakStorage.getStreakResponse();

      if (localStreak != null) {
        // Có data local → dùng luôn
        response = localStreak;
      } else {
        // Không có local (hoặc đã qua ngày mới) → gọi API
        final apiResponse = await _streakRemote.getStreak();

        // Kiểm tra và override canCheckIn nếu cần (đảm bảo API trả về đúng)
        response = _shouldAllowCheckIn(apiResponse);
        await _streakStorage.saveStreakResponse(response);
      }

      _logger.d('Get streak response: ${response.toJson()}');
      return ApiResponse.success(
        data: response,
        statusCode: 200,
        message: 'Get streak successful',
      );
    } catch (e) {
      _logger.e('Error getting streak: $e');
      return ApiResponse.failure(message: e.toString(), statusCode: 500);
    }
  }

  /// Kiểm tra xem có nên cho phép check-in không dựa trên nextCheckInDate hoặc lastCheckInDate
  StreakResponse _shouldAllowCheckIn(StreakResponse response) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    bool shouldAllow = false;

    // Kiểm tra dựa trên nextCheckInDate (ưu tiên)
    if (response.nextCheckInDate != null) {
      final nextCheckInDay = DateTime(
        response.nextCheckInDate!.year,
        response.nextCheckInDate!.month,
        response.nextCheckInDate!.day,
      );

      // Nếu hôm nay >= nextCheckInDate, có thể check-in
      if (today.isAtSameMomentAs(nextCheckInDay) ||
          today.isAfter(nextCheckInDay)) {
        shouldAllow = true;
      }
    }
    // Kiểm tra dựa trên lastCheckInDate
    else if (response.lastCheckInDate != null) {
      final lastCheckInDay = DateTime(
        response.lastCheckInDate!.year,
        response.lastCheckInDate!.month,
        response.lastCheckInDate!.day,
      );

      // Nếu hôm nay khác với ngày check-in cuối, có thể check-in
      if (!today.isAtSameMomentAs(lastCheckInDay)) {
        shouldAllow = true;
      }
    }

    // Nếu cần override canCheckIn
    if (shouldAllow && !response.canCheckIn) {
      return StreakResponse(
        currentStreak: response.currentStreak,
        longestStreak: response.longestStreak,
        lastCheckInDate: response.lastCheckInDate,
        currentStreakStartDate: response.currentStreakStartDate,
        canCheckIn: true,
        nextCheckInDate: response.nextCheckInDate,
      );
    }

    return response;
  }

  @override
  Future<ApiResponse<CheckInResponse>> checkIn() async {
    try {
      final response = await _streakRemote.checkIn();

      final streakResponse = await _streakStorage.getStreakResponse();
      if (streakResponse != null) {
        await _streakStorage.saveStreakResponse(
          StreakResponse(
            currentStreak: response.currentStreak,
            longestStreak: response.longestStreak,
            lastCheckInDate: response.checkInDate,
            currentStreakStartDate: streakResponse.currentStreakStartDate,
            canCheckIn: false,
            nextCheckInDate: response.checkInDate.add(const Duration(days: 1)),
          ),
        );
      } else {
        await _streakStorage.saveStreakResponse(
          StreakResponse(
            currentStreak: response.currentStreak,
            longestStreak: response.longestStreak,
            lastCheckInDate: response.checkInDate,
            currentStreakStartDate: response.checkInDate,
            canCheckIn: false,
            nextCheckInDate: response.checkInDate.add(const Duration(days: 1)),
          ),
        );
      }
      _logger.d('Check-in response: ${response.toJson()}');
      return ApiResponse.success(
        data: response,
        statusCode: 200,
        message: response.message,
      );
    } catch (e) {
      _logger.e('Error performing check-in: $e');
      return ApiResponse.failure(message: e.toString(), statusCode: 500);
    }
  }
}
