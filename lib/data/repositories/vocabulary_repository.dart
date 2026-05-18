import 'dart:async';

import 'package:ielts_learning/core/base/api_response.dart';
import 'package:ielts_learning/data/sources/locals/vocabulary_storage.dart';
import 'package:ielts_learning/data/sources/remotes/vocabulary_remote.dart';
import 'package:ielts_learning/models/enums/vocabulary_type.dart';
import 'package:ielts_learning/models/vocabulary_model.dart';
import 'package:injectable/injectable.dart';
import 'package:rxdart/rxdart.dart';

abstract interface class VocabularyRepository {
  Future<ApiResponse<VocabularyResponse>> getVocabularies({
    int page = 1,
    int limit = 10,
    VocabularyStatusEnum? status,
    bool forceRefresh = false,
  });

  Future<ApiResponse<VocabularyModel>> getVocabularyById(String id);

  Future<ApiResponse<VocabularyModel>> createVocabulary({
    required String keyword,
    String? meaning,
    String? pronunciation,
    String? type,
    String? example,
  });

  Future<ApiResponse<VocabularyModel>> updateStatusVocabulary(
    String id,
    VocabularyStatusEnum status,
  );

  Future<ApiResponse<bool>> deleteVocabulary(String id);

  /// Stream vocabularies with auto-refresh capability
  Stream<ApiResponse<VocabularyResponse>> watchVocabularies({
    int page = 1,
    int limit = 10,
    VocabularyStatusEnum? status,
    Duration refreshInterval = const Duration(minutes: 5),
  });

  /// Manually refresh vocabularies stream
  void refreshVocabularies();

  /// Dispose resources
  void dispose();
}

@LazySingleton(as: VocabularyRepository)
class VocabularyRepositoryImpl implements VocabularyRepository {
  final VocabularyRemote _vocabularyRemote;
  final VocabularyStorage _vocabularyStorage;

  // Subject để control việc refresh manually
  final _refreshController = PublishSubject<void>();

  // Cache latest data
  ApiResponse<VocabularyResponse>? _cachedResponse;

  VocabularyRepositoryImpl(this._vocabularyRemote, this._vocabularyStorage);

  @override
  Future<ApiResponse<VocabularyResponse>> getVocabularies({
    int page = 1,
    int limit = 10,
    VocabularyStatusEnum? status,
    bool forceRefresh = false,
  }) async {
    try {
      // Try to get from cache first (only for first page and no filter)
      if (!forceRefresh && page == 1 && status == null) {
        final cachedVocabularies = await _vocabularyStorage.getVocabularies();
        if (cachedVocabularies != null && cachedVocabularies.isNotEmpty) {
          final cachedResponse = VocabularyResponse(
            data: cachedVocabularies,
            total: cachedVocabularies.length,
            page: 1,
            limit: limit,
          );

          _cachedResponse = ApiResponse.success(
            data: cachedResponse,
            statusCode: 200,
            message: 'Vocabularies retrieved from cache',
          );

          return _cachedResponse!;
        }
      }

      // Fetch from remote
      final response = await _vocabularyRemote.getVocabularies(
        page: page,
        limit: limit,
        status: status,
      );

      // Save to cache (only first page without filter)
      if (page == 1 && status == null) {
        await _vocabularyStorage.saveVocabularies(response.data);
      }

      _cachedResponse = ApiResponse.success(
        data: response,
        statusCode: 200,
        message: 'Vocabularies retrieved successfully',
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
  Future<ApiResponse<VocabularyModel>> getVocabularyById(String id) async {
    try {
      // Try cache first
      final cachedVocabulary = await _vocabularyStorage.getVocabularyById(id);
      if (cachedVocabulary != null) {
        return ApiResponse.success(
          data: cachedVocabulary,
          statusCode: 200,
          message: 'Vocabulary retrieved from cache',
        );
      }

      // Fetch from remote
      final vocabulary = await _vocabularyRemote.getVocabularyById(id);

      // Save to cache
      await _vocabularyStorage.saveVocabulary(vocabulary);

      return ApiResponse.success(
        data: vocabulary,
        statusCode: 200,
        message: 'Vocabulary retrieved successfully',
      );
    } catch (e) {
      return ApiResponse.failure(message: e.toString(), statusCode: 500);
    }
  }

  @override
  Future<ApiResponse<VocabularyModel>> createVocabulary({
    required String keyword,
    String? meaning,
    String? pronunciation,
    String? type,
    String? example,
  }) async {
    try {
      final vocabulary = await _vocabularyRemote.createVocabulary(
        keyword: keyword,
        meaning: meaning,
        pronunciation: pronunciation,
        type: type,
        example: example,
      );

      // Add to cache
      await _vocabularyStorage.saveVocabulary(vocabulary);

      // Trigger refresh to update stream listeners
      _refreshController.add(null);

      return ApiResponse.success(
        data: vocabulary,
        statusCode: 201,
        message: 'Vocabulary created successfully',
      );
    } catch (e) {
      return ApiResponse.failure(message: e.toString(), statusCode: 500);
    }
  }

  @override
  Future<ApiResponse<VocabularyModel>> updateStatusVocabulary(
    String id,
    VocabularyStatusEnum status,
  ) async {
    try {
      final vocabulary = await _vocabularyRemote.updateStatusVocabulary(
        id,
        status,
      );

      // Update cache
      await _vocabularyStorage.saveVocabulary(vocabulary);

      // Trigger refresh to update stream listeners
      _refreshController.add(null);

      return ApiResponse.success(
        data: vocabulary,
        statusCode: 200,
        message: 'Vocabulary updated successfully',
      );
    } catch (e) {
      return ApiResponse.failure(message: e.toString(), statusCode: 500);
    }
  }

  @override
  Future<ApiResponse<bool>> deleteVocabulary(String id) async {
    try {
      await _vocabularyRemote.deleteVocabulary(id);

      // Remove from cache
      await _vocabularyStorage.removeVocabulary(id);

      // Trigger refresh to update stream listeners
      _refreshController.add(null);

      return ApiResponse.success(
        data: true,
        statusCode: 200,
        message: 'Vocabulary deleted successfully',
      );
    } catch (e) {
      return ApiResponse.failure(message: e.toString(), statusCode: 500);
    }
  }

  @override
  Stream<ApiResponse<VocabularyResponse>> watchVocabularies({
    int page = 1,
    int limit = 10,
    VocabularyStatusEnum? status,
    Duration refreshInterval = const Duration(minutes: 5),
  }) {
    // Combine periodic timer với manual refresh
    final periodicStream = Stream.periodic(refreshInterval).startWith(null);

    return Rx.merge([
          // Auto refresh mỗi X phút
          periodicStream,
          // Manual refresh trigger
          _refreshController.stream,
        ])
        .asyncMap(
          (_) => getVocabularies(
            page: page,
            limit: limit,
            status: status,
            forceRefresh: true,
          ),
        )
        .shareReplay(maxSize: 1); // Share stream và cache latest value
  }

  @override
  void refreshVocabularies() {
    // Clear cache để force fetch from remote
    _vocabularyStorage.clearVocabularies();
    _refreshController.add(null);
  }

  @override
  void dispose() {
    _refreshController.close();
  }
}
