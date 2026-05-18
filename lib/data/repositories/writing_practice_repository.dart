import 'package:ielts_learning/core/base/api_response.dart';
import 'package:ielts_learning/data/sources/locals/writing_practice_storage.dart';
import 'package:ielts_learning/data/sources/remotes/writing_practice_remote.dart';
import 'package:ielts_learning/models/writing_practice_model.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

abstract interface class WritingPracticeRepository {
  Future<ApiResponse<List<WritingCategory>>> getCategories({
    required String type,
    required String level,
    String? category,
    bool forceRefresh = false,
  });

  Future<ApiResponse<List<WritingExerciseListItem>>> getExercises({
    required int categoryId,
    bool forceRefresh = false,
  });

  Future<ApiResponse<WritingExerciseDetail>> getExerciseDetail({
    required int exerciseId,
    bool forceRefresh = false,
  });

  Future<ApiResponse<WritingHintsResponse>> getHints({
    required int exerciseId,
    required int segmentIndex,
  });

  Future<ApiResponse<WritingSubmitResponse>> submitSegment({
    required int exerciseId,
    required int segmentIndex,
    required String userAnswer,
  });

  String? getDraftTranslation(int exerciseId, int segmentIndex);

  Future<void> saveDraftTranslation(
    int exerciseId,
    int segmentIndex,
    String translation,
  );

  Future<void> clearDraftTranslation(int exerciseId, int segmentIndex);

  Future<void> clearAllDraftsForExercise(int exerciseId);

  Future<void> clearAllCache();
}

@LazySingleton(as: WritingPracticeRepository)
class WritingPracticeRepositoryImpl implements WritingPracticeRepository {
  final WritingPracticeRemote _remote;
  final WritingPracticeStorage _storage;
  final Logger _logger;

  WritingPracticeRepositoryImpl(this._remote, this._storage, this._logger);

  static const Duration _categoriesCacheDuration = Duration(hours: 24);
  static const Duration _exercisesCacheDuration = Duration(hours: 1);

  @override
  Future<ApiResponse<List<WritingCategory>>> getCategories({
    required String type,
    required String level,
    String? category,
    bool forceRefresh = false,
  }) async {
    try {
      // Include category in cache key to differentiate between different categories
      final cacheKey = '${type}_${level}_${category ?? 'all'}';

      if (!forceRefresh) {
        final cached = _storage.getCategories(type, level, category: category);
        final lastSync = _storage.getLastSyncTime(cacheKey);

        if (cached != null && lastSync != null) {
          final diff = DateTime.now().difference(lastSync);
          if (diff < _categoriesCacheDuration) {
            return ApiResponse.success(
              data: cached,
              statusCode: 200,
              message: 'Categories from cache',
            );
          }
        }
      }

      final response = await _remote.getCategories(
        type: type,
        level: level,
        category: category,
      );

      await _storage.setCategories(type, level, response, category: category);
      await _storage.setLastSyncTime(cacheKey);

      return ApiResponse.success(
        data: response,
        statusCode: 200,
        message: 'Categories fetched successfully',
      );
    } catch (e) {
      _logger.e('Error in getCategories: $e');
      return ApiResponse.failure(message: e.toString(), statusCode: 500);
    }
  }

  @override
  Future<ApiResponse<List<WritingExerciseListItem>>> getExercises({
    required int categoryId,
    bool forceRefresh = false,
  }) async {
    try {
      final cacheKey = 'exercises_$categoryId';

      if (!forceRefresh) {
        final cached = _storage.getExerciseList(categoryId);
        final lastSync = _storage.getLastSyncTime(cacheKey);

        if (cached != null && lastSync != null) {
          final diff = DateTime.now().difference(lastSync);
          if (diff < _exercisesCacheDuration) {
            return ApiResponse.success(
              data: cached,
              statusCode: 200,
              message: 'Exercises from cache',
            );
          }
        }
      }

      final response = await _remote.getExercises(categoryId: categoryId);

      await _storage.setExerciseList(categoryId, response);
      await _storage.setLastSyncTime(cacheKey);

      return ApiResponse.success(
        data: response,
        statusCode: 200,
        message: 'Exercises fetched successfully',
      );
    } catch (e) {
      _logger.e('Error in getExercises: $e');
      return ApiResponse.failure(message: e.toString(), statusCode: 500);
    }
  }

  @override
  Future<ApiResponse<WritingExerciseDetail>> getExerciseDetail({
    required int exerciseId,
    bool forceRefresh = false,
  }) async {
    try {
      if (!forceRefresh) {
        final cached = _storage.getExerciseDetail(exerciseId);
        if (cached != null) {
          if (cached.userProgress.status != 'completed') {
            return ApiResponse.success(
              data: cached,
              statusCode: 200,
              message: 'Exercise detail from cache',
            );
          }
        }
      }

      final response = await _remote.getExerciseDetail(exerciseId: exerciseId);

      await _storage.setExerciseDetail(exerciseId, response);

      return ApiResponse.success(
        data: response,
        statusCode: 200,
        message: 'Exercise detail fetched successfully',
      );
    } catch (e) {
      _logger.e('Error in getExerciseDetail: $e');
      return ApiResponse.failure(message: e.toString(), statusCode: 500);
    }
  }

  @override
  Future<ApiResponse<WritingHintsResponse>> getHints({
    required int exerciseId,
    required int segmentIndex,
  }) async {
    try {
      final response = await _remote.getHints(
        exerciseId: exerciseId,
        segmentIndex: segmentIndex,
      );

      return ApiResponse.success(
        data: response,
        statusCode: 200,
        message: 'Hints fetched successfully',
      );
    } catch (e) {
      _logger.e('Error in getHints: $e');
      return ApiResponse.failure(message: e.toString(), statusCode: 500);
    }
  }

  @override
  Future<ApiResponse<WritingSubmitResponse>> submitSegment({
    required int exerciseId,
    required int segmentIndex,
    required String userAnswer,
  }) async {
    try {
      _logger.d('Submitting segment answer');
      final response = await _remote.submitSegment(
        exerciseId: exerciseId,
        segmentIndex: segmentIndex,
        userAnswer: userAnswer,
      );

      await _storage.clearExerciseDetail(exerciseId);

      await _storage.clearDraftTranslation(exerciseId, segmentIndex);

      return ApiResponse.success(
        data: response,
        statusCode: 200,
        message: 'Segment submitted successfully',
      );
    } catch (e) {
      _logger.e('Error in submitSegment: $e');
      return ApiResponse.failure(message: e.toString(), statusCode: 500);
    }
  }

  @override
  String? getDraftTranslation(int exerciseId, int segmentIndex) {
    return _storage.getDraftTranslation(exerciseId, segmentIndex);
  }

  @override
  Future<void> saveDraftTranslation(
    int exerciseId,
    int segmentIndex,
    String translation,
  ) async {
    await _storage.setDraftTranslation(exerciseId, segmentIndex, translation);
  }

  @override
  Future<void> clearDraftTranslation(int exerciseId, int segmentIndex) async {
    await _storage.clearDraftTranslation(exerciseId, segmentIndex);
  }

  @override
  Future<void> clearAllDraftsForExercise(int exerciseId) async {
    await _storage.clearAllDraftsForExercise(exerciseId);
  }

  @override
  Future<void> clearAllCache() async {
    await _storage.clearAllCache();
  }
}
