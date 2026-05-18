import 'package:dio/dio.dart';
import 'package:ielts_learning/models/listening_practice_model.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

abstract interface class PracticeListeningRemote {
  Future<List<CategoryPracticeListening>> getCategories();
  Future<List<SessionListeningPractice>> getSessionsByCategoryId(
    int categoryId,
  );
  Future<void> submitAnswer(SubmitPracticeListening body);
}

@LazySingleton(as: PracticeListeningRemote)
class PracticeListeningRemoteImpl implements PracticeListeningRemote {
  final Dio _dio;
  final Logger _logger;

  PracticeListeningRemoteImpl(@Named('authorized') this._dio, this._logger);

  @override
  Future<List<CategoryPracticeListening>> getCategories() async {
    try {
      final response = await _dio.get('/v1/practice-listening/categories');
      _logger.d('Get categories response: ${response.statusCode}');
      if (response.statusCode == 200 && response.data != null) {
        _logger.d('Categories data: ${response.data}');
        return (response.data as List)
            .map(
              (e) =>
                  CategoryPracticeListening.fromJson(e as Map<String, dynamic>),
            )
            .toList();
      } else {
        _logger.e('Failed to get categories: ${response.extra['message']}');
        throw Exception(
          'Failed to get categories: ${response.extra['message']}',
        );
      }
    } catch (e) {
      _logger.e('Failed to get categories: $e');
      throw Exception('Failed to get categories: $e');
    }
  }

  @override
  Future<List<SessionListeningPractice>> getSessionsByCategoryId(
    int categoryId,
  ) async {
    try {
      final response = await _dio.get(
        '/v1/practice-listening/sessions/$categoryId',
      );
      _logger.d('Get sessions response: ${response.statusCode}');
      if (response.statusCode == 200 && response.data != null) {
        return (response.data as List)
            .map(
              (e) =>
                  SessionListeningPractice.fromJson(e as Map<String, dynamic>),
            )
            .toList();
      } else {
        _logger.e('Failed to get sessions: ${response.extra['message']}');
        throw Exception('Failed to get sessions: ${response.extra['message']}');
      }
    } catch (e) {
      _logger.e('Failed to get sessions: $e');
      throw Exception('Failed to get sessions: $e');
    }
  }

  @override
  Future<void> submitAnswer(SubmitPracticeListening body) async {
    try {
      final response = await _dio.post(
        '/v1/practice-listening/submit',
        data: body.toJson(),
      );
      _logger.d('Submit answer response: ${response.statusCode}');
      if (response.statusCode == 201) {
        return;
      } else {
        _logger.e('Failed to submit answer: ${response.extra['message']}');
        throw Exception(
          'Failed to submit answer: ${response.extra['message']}',
        );
      }
    } catch (e) {
      _logger.e('Failed to submit answer: $e');
      throw Exception('Failed to submit answer: $e');
    }
  }
}
