part of 'ranking_bloc.dart';

@freezed
sealed class RankingState with _$RankingState {
  const factory RankingState({
    Failure? failure,
    @Default(false) bool isLoading,
    @Default(false) bool isRefreshing,
    RankingResponse? rankingResponse,
  }) = _RankingState;
}

