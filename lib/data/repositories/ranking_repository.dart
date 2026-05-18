import 'dart:async';

import 'package:ielts_learning/core/base/api_response.dart';
import 'package:ielts_learning/data/sources/remotes/ranking_remote.dart';
import 'package:ielts_learning/models/ranking_response_model.dart';
import 'package:injectable/injectable.dart';
import 'package:rxdart/rxdart.dart';

abstract interface class RankingRepository {
  Future<ApiResponse<RankingResponse>> getRankings({int limit = 10});

  /// Stream rankings with auto-refresh capability
  Stream<ApiResponse<RankingResponse>> watchRankings({
    int limit = 10,
    Duration refreshInterval = const Duration(seconds: 30),
  });

  /// Manually refresh rankings stream
  void refreshRankings();

  /// Dispose resources
  void dispose();
}

@LazySingleton(as: RankingRepository)
class RankingRepositoryImpl implements RankingRepository {
  final RankingRemote _rankingRemote;

  // Subject để control việc refresh manually
  final _refreshController = PublishSubject<void>();

  // Cache latest data
  ApiResponse<RankingResponse>? _cachedResponse;

  RankingRepositoryImpl(this._rankingRemote);

  @override
  Future<ApiResponse<RankingResponse>> getRankings({int limit = 10}) async {
    try {
      final response = await _rankingRemote.getRankings(limit: limit);

      _cachedResponse = ApiResponse.success(
        data: response,
        statusCode: 200,
        message: 'Rankings retrieved successfully',
      );

      return _cachedResponse!;
    } catch (e) {
      _cachedResponse = ApiResponse.failure(
        message: e.toString(),
        statusCode: 500,
      );
      return _cachedResponse!;
    }
  }

  @override
  Stream<ApiResponse<RankingResponse>> watchRankings({
    int limit = 10,
    Duration refreshInterval = const Duration(seconds: 30),
  }) {
    // Combine periodic timer với manual refresh
    final periodicStream = Stream.periodic(refreshInterval).startWith(null);
    
    return Rx.merge([
          // Auto refresh mỗi X giây
          periodicStream,
          // Manual refresh trigger - luôn emit khi refresh để reset isRefreshing state
          _refreshController.stream,
        ])
        .asyncMap((_) => getRankings(limit: limit))
        // Không dùng distinct() vì nó chặn emit khi refresh manual
        // Flutter Bloc đã có built-in optimization để tránh rebuild không cần thiết
        .shareReplay(maxSize: 1); // Share stream và cache latest value
  }

  @override
  void refreshRankings() {
    _refreshController.add(null);
  }

  @override
  void dispose() {
    _refreshController.close();
  }
}
