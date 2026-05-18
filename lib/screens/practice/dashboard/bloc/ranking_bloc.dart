import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ielts_learning/core/base/api_response.dart';
import 'package:ielts_learning/data/repositories/ranking_repository.dart';
import 'package:ielts_learning/models/ranking_response_model.dart';
import 'package:logger/logger.dart';

part 'ranking_bloc.freezed.dart';
part 'ranking_event.dart';
part 'ranking_state.dart';

class RankingBloc extends Bloc<RankingEvent, RankingState> {
  final RankingRepository _rankingRepository;
  final Logger _logger;
  StreamSubscription<ApiResponse<RankingResponse>>? _rankingSubscription;

  RankingBloc(this._rankingRepository, this._logger)
      : super(const RankingState()) {
    on<_StartWatchingRankings>(_onStartWatchingRankings);
    on<_RankingsUpdated>(_onRankingsUpdated);
    on<_RefreshRankings>(_onRefreshRankings);
    on<_StopWatchingRankings>(_onStopWatchingRankings);
  }

  Future<void> _onStartWatchingRankings(
    _StartWatchingRankings event,
    Emitter<RankingState> emit,
  ) async {
    try {
      emit(state.copyWith(isLoading: true, failure: null));

      _logger.d('Starting to watch rankings with limit: ${event.limit}');

      // Cancel existing subscription if any
      await _rankingSubscription?.cancel();

      // Subscribe to rankings stream
      _rankingSubscription = _rankingRepository
          .watchRankings(
            limit: event.limit,
            refreshInterval: event.refreshInterval,
          )
          .listen(
            (result) {
              add(RankingEvent.rankingsUpdated(result));
            },
            onError: (error) {
              _logger.e('Stream error: $error');
              add(
                RankingEvent.rankingsUpdated(
                  ApiResponse.failure(
                    message: error.toString(),
                    statusCode: 500,
                  ),
                ),
              );
            },
          );
    } catch (e) {
      _logger.e('Error starting rankings watch: $e');
      emit(
        state.copyWith(
          isLoading: false,
          failure: Failure(
            message: 'Failed to start watching rankings: $e',
            statusCode: 500,
          ),
        ),
      );
    }
  }

  void _onRankingsUpdated(
    _RankingsUpdated event,
    Emitter<RankingState> emit,
  ) {
    final result = event.result;

    if (result.isSuccess) {
      final data = result.dataOrNull;
      _logger.d('Rankings updated: ${data?.rankings.length} items');

      emit(
        state.copyWith(
          isLoading: false,
          isRefreshing: false,
          rankingResponse: data,
          failure: null,
        ),
      );
    } else if (result.isFailure) {
      final failure = result as Failure;
      _logger.e('Rankings update failed: ${failure.message}');

      emit(
        state.copyWith(
          isLoading: false,
          isRefreshing: false,
          failure: failure,
        ),
      );
    }
  }

  void _onRefreshRankings(
    _RefreshRankings event,
    Emitter<RankingState> emit,
  ) {
    emit(state.copyWith(isRefreshing: true, failure: null));
    _logger.d('Manual refresh triggered');
    _rankingRepository.refreshRankings();
  }

  Future<void> _onStopWatchingRankings(
    _StopWatchingRankings event,
    Emitter<RankingState> emit,
  ) async {
    _logger.d('Stopping rankings watch');
    await _rankingSubscription?.cancel();
    _rankingSubscription = null;
  }

  @override
  Future<void> close() {
    _rankingSubscription?.cancel();
    return super.close();
  }
}

