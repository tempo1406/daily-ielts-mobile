import 'package:dio/dio.dart';
import 'package:ielts_learning/models/enums/vocabulary_type.dart';
import 'package:ielts_learning/models/vocabulary_model.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

abstract interface class VocabularyRemote {
  Future<VocabularyResponse> getVocabularies({
    int page = 1,
    int limit = 10,
    VocabularyStatusEnum? status,
  });

  Future<VocabularyModel> getVocabularyById(String id);

  Future<VocabularyModel> createVocabulary({
    required String keyword,
    String? meaning,
    String? pronunciation,
    String? type,
    String? example,
  });

  Future<VocabularyModel> updateStatusVocabulary(
    String id,
    VocabularyStatusEnum status,
  );

  Future<void> deleteVocabulary(String id);
}

@LazySingleton(as: VocabularyRemote)
class VocabularyRemoteImpl implements VocabularyRemote {
  final Dio _dio;
  final Logger _logger;

  VocabularyRemoteImpl(@Named('authorized') this._dio, this._logger);

  @override
  Future<VocabularyResponse> getVocabularies({
    int page = 1,
    int limit = 10,
    VocabularyStatusEnum? status,
  }) async {
    try {
      _logger.d(
        'Getting vocabularies - page: $page, limit: $limit, status: $status',
      );

      final queryParams = {
        'page': page,
        'limit': limit,
        if (status != null && status != VocabularyStatusEnum.all)
          'status': status.value,
      };

      final response = await _dio.get(
        '/v1/vocabulary',
        queryParameters: queryParams,
      );

      _logger.d('Get vocabularies response: ${response.data}');

      if (response.statusCode == 200 && response.data != null) {
        if (response.data is List) {
          final vocabularies =
              (response.data as List)
                  .map(
                    (e) => VocabularyModel.fromJson(e as Map<String, dynamic>),
                  )
                  .toList();

          return VocabularyResponse(
            data: vocabularies,
            total: vocabularies.length,
            page: page,
            limit: limit,
          );
        } else if (response.data is Map<String, dynamic>) {
          return VocabularyResponse.fromJson(response.data);
        } else {
          throw Exception('Unexpected response format');
        }
      } else {
        throw Exception(
          'Failed to get vocabularies: ${response.statusMessage}',
        );
      }
    } catch (e) {
      _logger.e('Error getting vocabularies: $e');
      throw Exception('Failed to get vocabularies: $e');
    }
  }

  @override
  Future<VocabularyModel> getVocabularyById(String id) async {
    try {
      _logger.d('Getting vocabulary by id: $id');

      final response = await _dio.get('/v1/vocabulary/$id');

      _logger.d('Get vocabulary by id response: ${response.data}');

      if (response.statusCode == 200 && response.data != null) {
        return VocabularyModel.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to get vocabulary: ${response.statusMessage}');
      }
    } catch (e) {
      _logger.e('Error getting vocabulary: $e');
      throw Exception('Failed to get vocabulary: $e');
    }
  }

  @override
  Future<VocabularyModel> createVocabulary({
    required String keyword,
    String? meaning,
    String? pronunciation,
    String? type,
    String? example,
  }) async {
    try {
      final Map<String, dynamic> requestBody = {
        'keyword': keyword,
        if (meaning != null ||
            pronunciation != null ||
            type != null ||
            example != null)
          'details': {
            if (meaning != null) 'meaning': meaning,
            if (pronunciation != null) 'pronunciation': pronunciation,
            if (type != null) 'type': type,
            if (example != null) 'example': example,
            'synonyms': <String>[],
            'antonyms': <String>[],
            'relatedWords': <String>[],
          },
      };

      final response = await _dio.post(
        '/v1/vocabulary',
        data: requestBody,
      );

      if (response.statusCode == 201 && response.data != null) {
        final vocabulary = VocabularyModel.fromJson(response.data as Map<String, dynamic>);
        return vocabulary;
      } else {
        throw Exception(
          'Failed to create vocabulary: ${response.statusMessage}',
        );
      }
    } catch (e) {
      _logger.e('Error creating vocabulary: $e');
      throw Exception('Failed to create vocabulary: $e');
    }
  }

  @override
  Future<VocabularyModel> updateStatusVocabulary(
    String id,
    VocabularyStatusEnum status,
  ) async {
    try {
      _logger.d('Updating status vocabulary: $id with status: $status');

      final response = await _dio.put(
        '/v1/vocabulary/$id/status',
        data: {'status': status.value},
      );

      _logger.d('Update status vocabulary response: ${response.data}');

      if (response.statusCode == 200 && response.data != null) {
        return VocabularyModel.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw Exception(
          'Failed to update vocabulary: ${response.statusMessage}',
        );
      }
    } catch (e) {
      _logger.e('Error updating vocabulary: $e');
      throw Exception('Failed to update vocabulary: $e');
    }
  }

  @override
  Future<void> deleteVocabulary(String id) async {
    try {
      _logger.d('Deleting vocabulary: $id');

      final response = await _dio.delete('/v1/vocabulary/$id');

      _logger.d('Delete vocabulary response: ${response.data}');

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception(
          'Failed to delete vocabulary: ${response.statusMessage}',
        );
      }
    } catch (e) {
      _logger.e('Error deleting vocabulary: $e');
      throw Exception('Failed to delete vocabulary: $e');
    }
  }
}
