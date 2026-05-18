import 'package:dio/dio.dart';
import 'package:ielts_learning/models/writing_practice_model.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

abstract interface class WritingPracticeRemote {
  Future<List<WritingCategory>> getCategories({
    required String type,
    required String level,
    String? category,
  });

  Future<List<WritingExerciseListItem>> getExercises({required int categoryId});

  Future<WritingExerciseDetail> getExerciseDetail({required int exerciseId});

  Future<WritingHintsResponse> getHints({
    required int exerciseId,
    required int segmentIndex,
  });

  Future<WritingSubmitResponse> submitSegment({
    required int exerciseId,
    required int segmentIndex,
    required String userAnswer,
  });
}

@LazySingleton(as: WritingPracticeRemote)
class WritingPracticeRemoteImpl implements WritingPracticeRemote {
  final Dio _dio;
  final Logger _logger;

  WritingPracticeRemoteImpl(@Named('authorized') this._dio, this._logger);

  @override
  Future<List<WritingCategory>> getCategories({
    required String type,
    required String level,
    String? category,
  }) async {
    try {
      final queryParams = {
        'type': type,
        'level': level,
        if (category != null && category.isNotEmpty) 'category': category,
      };

      final response = await _dio.get(
        '/v1/practice-writing/categories',
        queryParameters: queryParams,
      );

      final apiStatusCode = response.extra['apiStatusCode'] as int?;
      final apiMessage = response.extra['apiMessage'] as String?;
      if (apiStatusCode == 200 && response.data != null) {
        final List<dynamic> data = response.data as List<dynamic>;
        final categories =
            data.map((e) => WritingCategory.fromJson(e)).toList();
        return categories;
      } else {
        throw Exception('Get categories failed: $apiMessage');
      }
    } catch (e) {
      _logger.e('Error getting categories: $e');
      throw Exception('Get categories exception: $e');
    }
  }

  @override
  Future<List<WritingExerciseListItem>> getExercises({
    required int categoryId,
  }) async {
    try {
      final response = await _dio.get(
        '/v1/practice-writing/exercises',
        queryParameters: {'categoryId': categoryId},
      );

      final apiStatusCode = response.extra['apiStatusCode'] as int?;
      final apiMessage = response.extra['apiMessage'] as String?;
      if (apiStatusCode == 200 && response.data != null) {
        final List<dynamic> data = response.data as List<dynamic>;
        final exercises =
            data.map((e) => WritingExerciseListItem.fromJson(e)).toList();
        return exercises;
      } else {
        throw Exception('Get exercises failed: $apiMessage');
      }
    } catch (e) {
      _logger.e('Error getting exercises: $e');
      throw Exception('Get exercises exception: $e');
    }
  }

  @override
  Future<WritingExerciseDetail> getExerciseDetail({
    required int exerciseId,
  }) async {
    try {
      final response = await _dio.get(
        '/v1/practice-writing/exercise/$exerciseId',
      );

      final apiStatusCode = response.extra['apiStatusCode'] as int?;
      final apiMessage = response.extra['apiMessage'] as String?;
      if (apiStatusCode == 200 && response.data != null) {
        final detail = WritingExerciseDetail.fromJson(response.data);
        return detail;
      } else {
        throw Exception('Get exercise detail failed: $apiMessage');
      }
    } catch (e) {
      _logger.e('Error getting exercise detail: $e');
      throw Exception('Get exercise detail exception: $e');
    }
  }

  @override
  Future<WritingHintsResponse> getHints({
    required int exerciseId,
    required int segmentIndex,
  }) async {
    try {
      final response = await _dio.get(
        '/v1/practice-writing/exercise/$exerciseId/hints',
        queryParameters: {'segmentIndex': segmentIndex},
      );

      final apiStatusCode = response.extra['apiStatusCode'] as int?;
      final apiMessage = response.extra['apiMessage'] as String?;
      if (apiStatusCode == 200 && response.data != null) {
        final hints = WritingHintsResponse.fromJson(response.data);
        return hints;
      } else {
        throw Exception('Get hints failed: $apiMessage');
      }
    } catch (e) {
      _logger.e('Error getting hints: $e');
      throw Exception('Get hints exception: $e');
    }
  }

  @override
  Future<WritingSubmitResponse> submitSegment({
    required int exerciseId,
    required int segmentIndex,
    required String userAnswer,
  }) async {
    try {
      final response = await _dio.post(
        '/v1/practice-writing/submit',
        data: {
          'exerciseId': exerciseId,
          'segmentIndex': segmentIndex,
          'userAnswer': userAnswer,
        },
      );

      final apiStatusCode = response.extra['apiStatusCode'] as int?;
      final apiMessage = response.extra['apiMessage'] as String?;
      if (apiStatusCode == 200 && response.data != null) {
        final submitResponse = WritingSubmitResponse.fromJson(response.data);
        return submitResponse;
      } else {
        throw Exception('Submit segment failed: $apiMessage');
      }
    } catch (e) {
      _logger.e('Error submitting segment: $e');
      throw Exception('Submit segment exception: $e');
    }
  }
}

