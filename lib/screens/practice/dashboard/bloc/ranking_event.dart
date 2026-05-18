part of 'ranking_bloc.dart';

@freezed
sealed class RankingEvent with _$RankingEvent {
  /// Start watching rankings with auto-refresh
  const factory RankingEvent.startWatchingRankings({
    @Default(10) int limit,
    @Default(Duration(seconds: 30)) Duration refreshInterval,
  }) = _StartWatchingRankings;

  /// Internal event when rankings stream emits new data
  const factory RankingEvent.rankingsUpdated(
    ApiResponse<RankingResponse> result,
  ) = _RankingsUpdated;

  /// Manually trigger refresh (không cần limit vì stream đã có config)
  const factory RankingEvent.refreshRankings() = _RefreshRankings;

  /// Stop watching rankings (cleanup)
  const factory RankingEvent.stopWatchingRankings() = _StopWatchingRankings;
}
