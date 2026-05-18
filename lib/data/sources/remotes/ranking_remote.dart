import 'package:dio/dio.dart';
import 'package:ielts_learning/models/ranking_response_model.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

abstract interface class RankingRemote {
  Future<RankingResponse> getRankings({int limit = 10});
}

@LazySingleton(as: RankingRemote)
class RankingRemoteImpl implements RankingRemote {
  final Dio _dio;
  final Logger _logger;

  RankingRemoteImpl(
    @Named('authorized') this._dio,
    this._logger,
  );

  @override
  Future<RankingResponse> getRankings({int limit = 10}) async {
    try {
      _logger.d('Getting rankings with limit: $limit');

      final response = await _dio.get(
        '/v1/ranking',
        queryParameters: {'limit': limit},
      );

      _logger.d('Get rankings response: ${response.data}');

      if (response.data != null && response.statusCode == 200) {
        // Response data đã được unwrap bởi AuthInterceptor
        // Nên response.data đã là array của rankings
        return RankingResponse.fromJson({
          'data': response.data,
        });
      } else {
        throw Exception(
          'Failed to get rankings: ${response.statusMessage}',
        );
      }
    } catch (e) {
      _logger.e('Error getting rankings: $e');
      throw Exception('Failed to get rankings: $e');
    }
  }
}

