import 'package:dio/dio.dart';
import 'package:ielts_learning/models/streak_model.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

abstract interface class StreakRemote {
  Future<StreakResponse> getStreak();
  Future<CheckInResponse> checkIn();
}

@LazySingleton(as: StreakRemote)
class StreakRemoteImpl implements StreakRemote {
  final Dio _dio;
  final Logger _logger;

  StreakRemoteImpl(
    @Named('authorized') this._dio,
    this._logger,
  );

  @override
  Future<StreakResponse> getStreak() async {
    try {
      _logger.d('Getting user streak');
      
      final response = await _dio.get('/v1/users/streak');
      _logger.d('Get streak response: ${response.data}');
      if (response.data != null && response.statusCode == 200) {
        return StreakResponse.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw Exception(
          'Failed to get streak: ${response.statusMessage}',
        );
      }
    } catch (e) {
      _logger.e('Error getting streak: $e');
      throw Exception('Failed to get streak: $e');
    }
  }

  @override
  Future<CheckInResponse> checkIn() async {
    try {
      _logger.d('Performing user check-in');
      
      final response = await _dio.post('/v1/users/check-in');
      _logger.d('Check-in response: ${response.data}');

      if (response.data != null && 
          (response.statusCode == 200 || response.statusCode == 201)) {
        return CheckInResponse.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw Exception(
          'Failed to check-in: ${response.statusMessage}',
        );
      }
    } catch (e) {
      _logger.e('Error performing check-in: $e');
      throw Exception('Failed to check-in: $e');
    }
  }
}