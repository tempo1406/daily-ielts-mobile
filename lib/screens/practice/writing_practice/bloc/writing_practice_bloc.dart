import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ielts_learning/core/base/api_response.dart';
import 'package:ielts_learning/data/repositories/writing_practice_repository.dart';
import 'package:ielts_learning/models/writing_practice_model.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

part 'writing_practice_bloc.freezed.dart';
part 'writing_practice_event.dart';
part 'writing_practice_state.dart';

@injectable
class WritingPracticeBloc
    extends Bloc<WritingPracticeEvent, WritingPracticeState> {
  final WritingPracticeRepository _repository;
  final Logger _logger;

  // Fixed order for paragraph categories
  static const _paragraphCategoryOrder = [
    'story',
    'report',
    'essay',
    'email',
    'article',
    'diary',
  ];

  // Fixed order for sentence categories
  static const _sentenceCategoryOrder = [
    'everyday-life',
    'health-medicine',
    'personal-communication',
    'public-services',
    'school-education',
    'shopping-money',
    'transportation-travel',
    'work-business',
  ];

  WritingPracticeBloc(this._repository, this._logger)
    : super(const WritingPracticeState()) {
    on<WritingPracticeEvent>((event, emit) async {
      switch (event) {
        case _GetCategories event:
          await _onGetCategories(emit, event);
          break;
        case _GetExercises event:
          await _onGetExercises(emit, event);
          break;
        case _GetExerciseDetail event:
          await _onGetExerciseDetail(emit, event);
          break;
        case _GetHints event:
          await _onGetHints(emit, event);
          break;
        case _GoToSegment event:
          _onGoToSegment(emit, event.segmentIndex);
          break;
        case _NextSegment _:
          _onNextSegment(emit);
          break;
        case _PreviousSegment _:
          _onPreviousSegment(emit);
          break;
        case _UpdateTranslation event:
          _onUpdateTranslation(emit, event.translation);
          break;
        case _LoadDraft event:
          _onLoadDraft(emit, event.exerciseId, event.segmentIndex);
          break;
        case _SaveDraft event:
          await _onSaveDraft(
            emit,
            event.exerciseId,
            event.segmentIndex,
            event.translation,
          );
          break;
        case _SubmitSegment event:
          await _onSubmitSegment(
            emit,
            event.exerciseId,
            event.segmentIndex,
            event.userAnswer,
          );
          break;
        case _ToggleVocabularyPanel _:
          _onToggleVocabularyPanel(emit);
          break;
        case _SelectVocabulary event:
          _onSelectVocabulary(emit, event.vocabulary);
          break;
        case _ClearExercise _:
          _onClearExercise(emit);
          break;
        case _ClearAllCache _:
          await _onClearAllCache(emit);
          break;
      }
    });
  }

  /// Sort categories by predefined order
  List<WritingCategory> _sortCategories(
    List<WritingCategory> categories,
    String type,
  ) {
    final order =
        type == 'paragraph' ? _paragraphCategoryOrder : _sentenceCategoryOrder;

    final sortedCategories = List<WritingCategory>.from(categories);
    sortedCategories.sort((a, b) {
      final indexA = order.indexOf(a.category);
      final indexB = order.indexOf(b.category);

      // If category not found in order list, put it at the end
      if (indexA == -1 && indexB == -1) return 0;
      if (indexA == -1) return 1;
      if (indexB == -1) return -1;

      return indexA.compareTo(indexB);
    });

    return sortedCategories;
  }

  Future<void> _onGetCategories(
    Emitter<WritingPracticeState> emit,
    _GetCategories event,
  ) async {
    try {
      // Clear exercises when fetching new categories
      emit(state.copyWith(isLoading: true, failure: null, exercises: []));

      final response = await _repository.getCategories(
        type: event.type,
        level: event.level,
        category: event.category,
        forceRefresh: event.forceRefresh,
      );

      response.fold(
        onSuccess: (success) {
          // Sort categories by predefined order
          final sortedCategories = _sortCategories(success.data, event.type);
          emit(state.copyWith(isLoading: false, categories: sortedCategories));
        },
        onFailure: (failure) {
          _logger.e('❌ Get categories failed: ${failure.message}');
          emit(state.copyWith(isLoading: false, failure: failure));
        },
      );
    } catch (e) {
      _logger.e('💥 Get categories exception: $e');
      emit(
        state.copyWith(
          isLoading: false,
          failure: Failure(message: e.toString(), statusCode: 500),
        ),
      );
    }
  }

  Future<void> _onGetExercises(
    Emitter<WritingPracticeState> emit,
    _GetExercises event,
  ) async {
    try {
      // Clear old exercise detail and current segment when fetching new exercises
      emit(
        state.copyWith(
          isLoading: true,
          failure: null,
          currentExercise: null,
          currentSegment: null,
          currentSegmentIndex: 0,
        ),
      );

      final response = await _repository.getExercises(
        categoryId: event.categoryId,
        forceRefresh: event.forceRefresh,
      );

      response.fold(
        onSuccess: (success) {
          emit(state.copyWith(isLoading: false, exercises: success.data));
        },
        onFailure: (failure) {
          _logger.e('❌ Get exercises failed: ${failure.message}');
          emit(state.copyWith(isLoading: false, failure: failure));
        },
      );
    } catch (e) {
      _logger.e('💥 Get exercises exception: $e');
      emit(
        state.copyWith(
          isLoading: false,
          failure: Failure(message: e.toString(), statusCode: 500),
        ),
      );
    }
  }

  Future<void> _onGetExerciseDetail(
    Emitter<WritingPracticeState> emit,
    _GetExerciseDetail event,
  ) async {
    try {
      emit(
        state.copyWith(
          isLoading: true,
          failure: null,
          currentHints: [], 
        ),
      );

      final response = await _repository.getExerciseDetail(
        exerciseId: event.exerciseId,
        forceRefresh: event.forceRefresh,
      );

      response.fold(
        onSuccess: (success) {
          final exercise = success.data;

          // Load draft for first segment
          final draft = _repository.getDraftTranslation(event.exerciseId, 0);

          // Calculate progress
          final completedCount = exercise.userProgress.completedSegments.length;
          final totalCount = exercise.segments.length;
          final progress =
              totalCount > 0 ? (completedCount / totalCount) * 100 : 0.0;

          // For sentence writing: use content.translation as the Vietnamese sentence
          // For paragraph writing: use segments
          final currentSentence =
              exercise.segments.isNotEmpty
                  ? exercise.segments[0]
                  : (exercise.content.translation ?? '');

          emit(
            state.copyWith(
              isLoading: false,
              currentExercise: exercise,
              currentSegmentIndex: 0,
              currentSegment: currentSentence,
              totalSegments: totalCount,
              completedSegments: completedCount,
              overallProgress: progress,
              currentTranslation: draft ?? '',
              isSegmentCompleted: false,
              lastSubmitResponse: null,
              currentHints: [], 
            ),
          );
        },
        onFailure: (failure) {
          _logger.e('Get exercise detail failed: ${failure.message}');
          emit(state.copyWith(isLoading: false, failure: failure));
        },
      );
    } catch (e) {
      _logger.e('Get exercise detail exception: $e');
      emit(
        state.copyWith(
          isLoading: false,
          failure: Failure(message: e.toString(), statusCode: 500),
        ),
      );
    }
  }

  Future<void> _onGetHints(
    Emitter<WritingPracticeState> emit,
    _GetHints event,
  ) async {
    try {
      emit(state.copyWith(isLoading: true, failure: null));

      final response = await _repository.getHints(
        exerciseId: event.exerciseId,
        segmentIndex: event.segmentIndex,
      );

      response.fold(
        onSuccess: (success) {
          emit(
            state.copyWith(
              isLoading: false,
              currentHints: success.data.hints,
              isVocabularyPanelOpen: true,
            ),
          );
        },
        onFailure: (failure) {
          _logger.e('Get hints failed: ${failure.message}');
          emit(state.copyWith(isLoading: false, failure: failure));
        },
      );
    } catch (e) {
      _logger.e('Get hints exception: $e');
      emit(
        state.copyWith(
          isLoading: false,
          failure: Failure(message: e.toString(), statusCode: 500),
        ),
      );
    }
  }

  void _onGoToSegment(Emitter<WritingPracticeState> emit, int segmentIndex) {
    if (state.currentExercise == null) return;

    final exercise = state.currentExercise!;
    if (segmentIndex < 0 || segmentIndex >= exercise.segments.length) {
      _logger.w('Invalid segment index: $segmentIndex');
      return;
    }

    // Load draft for this segment
    final draft = _repository.getDraftTranslation(exercise.id, segmentIndex);

    emit(
      state.copyWith(
        currentSegmentIndex: segmentIndex,
        currentSegment: exercise.segments[segmentIndex],
        currentTranslation: draft ?? '',
        isSegmentCompleted: false,
        lastSubmitResponse: null,
        currentHints: [],
        isVocabularyPanelOpen: false,
      ),
    );
  }

  void _onNextSegment(Emitter<WritingPracticeState> emit) {
    if (!state.isLastSegment) {
      _onGoToSegment(emit, state.currentSegmentIndex + 1);
    }
  }

  void _onPreviousSegment(Emitter<WritingPracticeState> emit) {
    if (!state.isFirstSegment) {
      _onGoToSegment(emit, state.currentSegmentIndex - 1);
    }
  }

  void _onUpdateTranslation(
    Emitter<WritingPracticeState> emit,
    String translation,
  ) {
    emit(state.copyWith(currentTranslation: translation));
  }

  void _onLoadDraft(
    Emitter<WritingPracticeState> emit,
    int exerciseId,
    int segmentIndex,
  ) {
    final draft = _repository.getDraftTranslation(exerciseId, segmentIndex);
    if (draft != null) {
      emit(state.copyWith(currentTranslation: draft));
    }
  }

  Future<void> _onSaveDraft(
    Emitter<WritingPracticeState> emit,
    int exerciseId,
    int segmentIndex,
    String translation,
  ) async {
    try {
      await _repository.saveDraftTranslation(
        exerciseId,
        segmentIndex,
        translation,
      );
    } catch (e) {
      _logger.e('Save draft failed: $e');
    }
  }

  Future<void> _onSubmitSegment(
    Emitter<WritingPracticeState> emit,
    int exerciseId,
    int segmentIndex,
    String userAnswer,
  ) async {
    try {
      emit(state.copyWith(isSubmitting: true, failure: null));

      final response = await _repository.submitSegment(
        exerciseId: exerciseId,
        segmentIndex: segmentIndex,
        userAnswer: userAnswer,
      );

      response.fold(
        onSuccess: (success) {
          // Update completed segments count if correct
          final newCompletedSegments =
              success.data.isCorrect
                  ? state.completedSegments + 1
                  : state.completedSegments;

          // Calculate new progress
          final newProgress =
              state.totalSegments > 0
                  ? (newCompletedSegments / state.totalSegments) * 100
                  : 0.0;

          emit(
            state.copyWith(
              isSubmitting: false,
              lastSubmitResponse: success.data,
              isSegmentCompleted: success.data.isCorrect,
              completedSegments: newCompletedSegments,
              overallProgress: newProgress,
              currentHints: [], 
            ),
          );
        },
        onFailure: (failure) {
          _logger.e('Submit failed: ${failure.message}');
          emit(state.copyWith(isSubmitting: false, failure: failure));
        },
      );
    } catch (e) {
      _logger.e('Submit exception: $e');
      emit(
        state.copyWith(
          isSubmitting: false,
          failure: Failure(message: e.toString(), statusCode: 500),
        ),
      );
    }
  }

  void _onToggleVocabularyPanel(Emitter<WritingPracticeState> emit) {
    emit(state.copyWith(isVocabularyPanelOpen: !state.isVocabularyPanelOpen));
  }

  void _onSelectVocabulary(
    Emitter<WritingPracticeState> emit,
    WritingVocabulary vocabulary,
  ) {
    emit(state.copyWith(selectedVocabulary: vocabulary));
  }

  void _onClearExercise(Emitter<WritingPracticeState> emit) {
    emit(const WritingPracticeState());
  }

  Future<void> _onClearAllCache(Emitter<WritingPracticeState> emit) async {
    try {
      await _repository.clearAllCache();
      emit(const WritingPracticeState());
    } catch (e) {
      _logger.e('Clear cache failed: $e');
    }
  }
}
