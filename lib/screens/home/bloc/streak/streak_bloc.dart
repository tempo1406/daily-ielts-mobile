import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ielts_learning/core/base/api_response.dart';
import 'package:ielts_learning/data/repositories/streak_repository.dart';
import 'package:ielts_learning/data/sources/locals/streak_storage.dart';
import 'package:ielts_learning/models/streak_model.dart';
import 'package:injectable/injectable.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:logger/logger.dart';

part 'streak_bloc.freezed.dart';
part 'streak_event.dart';
part 'streak_state.dart';

@injectable
class StreakBloc extends Bloc<StreakEvent, StreakState> {
  final StreakRepository _streakRepository;
  final StreakStorage _streakStorage;
  final Logger _logger;

  StreakBloc(this._streakRepository, this._streakStorage, this._logger)
    : super(const StreakState()) {
    on<StreakEvent>((event, emit) async {
      switch (event) {
        case _GetStreak _:
          await _onGetStreak(emit);
          break;
        case _CheckIn _:
          await _onCheckIn(emit);
          break;
        case _ClearStreakData _:
          await _onClearStreakData(emit);
          break;
      }
    });
  }

  Future<void> _onGetStreak(Emitter<StreakState> emit) async {
    try {
      emit(state.copyWith(isLoading: true));

      final response = await _streakRepository.getStreak();

      response.fold(
        onSuccess: (success) {
          emit(
            state.copyWith(
              isLoading: false,
              streakResponse: success.data,
              failure: null,
            ),
          );
        },
        onFailure: (failure) {
          emit(state.copyWith(isLoading: false, failure: failure));
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          failure: Failure(
            message: 'Failed to load streak: $e',
            statusCode: 500,
          ),
        ),
      );

      _logger.e('Exception in _onGetStreak: $e');
    }
  }

  Future<void> _onCheckIn(Emitter<StreakState> emit) async {
    try {
      emit(state.copyWith(isCheckingIn: true));

      final response = await _streakRepository.checkIn();

      response.fold(
        onSuccess: (success) {
          final updatedStreakResponse = StreakResponse(
            currentStreak: success.data.currentStreak,
            longestStreak: success.data.longestStreak,
            lastCheckInDate: success.data.checkInDate,
            currentStreakStartDate:
                state.streakResponse?.currentStreakStartDate,
            canCheckIn: false,
            nextCheckInDate: success.data.checkInDate.add(
              const Duration(days: 1),
            ),
          );

          emit(
            state.copyWith(
              isCheckingIn: false,
              checkInResponse: success.data,
              streakResponse: updatedStreakResponse,
            ),
          );
        },
        onFailure: (failure) {
          emit(state.copyWith(isCheckingIn: false, failure: failure));
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          isCheckingIn: false,
          failure: Failure(message: 'Check-in failed: $e', statusCode: 500),
        ),
      );

      _logger.e('Exception in _onCheckIn: $e');
    }
  }

  Future<void> _onClearStreakData(Emitter<StreakState> emit) async {
    try {
      await _streakStorage.clearStreakData();

      emit(
        state.copyWith(
          streakResponse: null,
          checkInResponse: null,
          failure: Failure(
            message: 'Failed to clear streak data',
            statusCode: 500,
          ),
        ),
      );

      _logger.d('Streak data cleared');
    } catch (e) {
      _logger.e('Failed to clear streak data: $e');
    }
  }
}
