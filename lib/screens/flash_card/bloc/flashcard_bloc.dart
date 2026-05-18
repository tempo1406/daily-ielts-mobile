import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ielts_learning/core/base/api_response.dart';
import 'package:ielts_learning/data/repositories/vocabulary_repository.dart';
import 'package:ielts_learning/models/enums/vocabulary_type.dart';
import 'package:ielts_learning/models/vocabulary_model.dart';
import 'package:injectable/injectable.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:logger/logger.dart';

part 'flashcard_bloc.freezed.dart';
part 'flashcard_event.dart';
part 'flashcard_state.dart';

@injectable
class FlashcardBloc extends Bloc<FlashcardEvent, FlashcardState> {
  final VocabularyRepository _vocabularyRepository;
  final Logger _logger;

  FlashcardBloc(this._vocabularyRepository, this._logger)
    : super(const FlashcardState()) {
    on<FlashcardEvent>((event, emit) async {
      switch (event) {
        case _LoadVocabularies _:
          await _onLoadVocabularies(emit);
          break;
        case _RefreshVocabularies _:
          await _onRefreshVocabularies(emit);
          break;
        case _FilterByStatus event:
          await _onFilterByStatus(event, emit);
          break;
        case _UpdateVocabularyStatus event:
          await _onUpdateVocabularyStatus(event, emit);
          break;
        case _SelectVocabulary event:
          _onSelectVocabulary(event, emit);
          break;
      }
    });
  }

  Future<void> _onLoadVocabularies(Emitter<FlashcardState> emit) async {
    try {
      emit(state.copyWith(isLoading: true, failure: null));

      final response = await _vocabularyRepository.getVocabularies(
        page: 1,
        limit: 9999,
        status:
            state.selectedStatus != null
                ? VocabularyStatusEnum.values.firstWhere(
                  (e) => e.value == state.selectedStatus,
                )
                : null,
      );

      response.fold(
        onSuccess: (success) {
          emit(
            state.copyWith(
              isLoading: false,
              vocabularies: success.data.data,
              total: success.data.total,
              failure: null,
            ),
          );
        },
        onFailure: (failure) {
          _logger.e('Failed to load vocabularies: ${failure.message}');
          emit(state.copyWith(isLoading: false, failure: failure));
        },
      );
    } catch (e) {
      _logger.e('Error loading vocabularies: $e');
      emit(
        state.copyWith(
          isLoading: false,
          failure: Failure(message: e.toString(), statusCode: 500),
        ),
      );
    }
  }

  Future<void> _onRefreshVocabularies(Emitter<FlashcardState> emit) async {
    try {
      final response = await _vocabularyRepository.getVocabularies(
        page: 1,
        limit: 9999,
        status:
            state.selectedStatus != null
                ? VocabularyStatusEnum.values.firstWhere(
                  (e) => e.value == state.selectedStatus,
                )
                : null,
        forceRefresh: true,
      );

      response.fold(
        onSuccess: (success) {
          emit(
            state.copyWith(
              vocabularies: success.data.data,
              total: success.data.total,
              failure: null,
            ),
          );
        },
        onFailure: (failure) {
          _logger.e('Failed to refresh vocabularies: ${failure.message}');
          emit(state.copyWith(failure: failure));
        },
      );
    } catch (e) {
      _logger.e('Error refreshing vocabularies: $e');
    }
  }

  Future<void> _onFilterByStatus(
    _FilterByStatus event,
    Emitter<FlashcardState> emit,
  ) async {
    try {
      emit(
        state.copyWith(
          isLoading: true,
          selectedStatus: event.status?.value,
          failure: null,
        ),
      );

      final response = await _vocabularyRepository.getVocabularies(
        page: 1,
        limit: 9999,
        status: event.status,
        forceRefresh: true,
      );

      response.fold(
        onSuccess: (success) {
          emit(
            state.copyWith(
              isLoading: false,
              vocabularies: success.data.data,
              total: success.data.total,
              failure: null,
            ),
          );
        },
        onFailure: (failure) {
          _logger.e('Failed to filter vocabularies: ${failure.message}');
          emit(state.copyWith(isLoading: false, failure: failure));
        },
      );
    } catch (e) {
      _logger.e('Error filtering vocabularies: $e');
      emit(
        state.copyWith(
          isLoading: false,
          failure: Failure(message: e.toString(), statusCode: 500),
        ),
      );
    }
  }

  Future<void> _onUpdateVocabularyStatus(
    _UpdateVocabularyStatus event,
    Emitter<FlashcardState> emit,
  ) async {
    try {
      emit(state.copyWith(isUpdating: true, failure: null));

      final response = await _vocabularyRepository.updateStatusVocabulary(
        event.id,
        event.status,
      );

      response.fold(
        onSuccess: (success) {
          // Update vocabulary in list
          final updatedVocabularies =
              state.vocabularies.map((vocab) {
                if (vocab.id == event.id) {
                  return success.data;
                }
                return vocab;
              }).toList();

          // Update selected vocabulary if it's the same
          final updatedSelectedVocabulary =
              state.selectedVocabulary?.id == event.id
                  ? success.data
                  : state.selectedVocabulary;

          emit(
            state.copyWith(
              isUpdating: false,
              vocabularies: updatedVocabularies,
              selectedVocabulary: updatedSelectedVocabulary,
              failure: null,
            ),
          );
        },
        onFailure: (failure) {
          _logger.e('Failed to update vocabulary status: ${failure.message}');
          emit(state.copyWith(isUpdating: false, failure: failure));
        },
      );
    } catch (e) {
      _logger.e('Error updating vocabulary status: $e');
      emit(
        state.copyWith(
          isUpdating: false,
          failure: Failure(message: e.toString(), statusCode: 500),
        ),
      );
    }
  }

  void _onSelectVocabulary(
    _SelectVocabulary event,
    Emitter<FlashcardState> emit,
  ) {
    emit(state.copyWith(selectedVocabulary: event.vocabulary));
  }
}
