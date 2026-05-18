import 'package:ielts_learning/core/base/api_response.dart';
import 'package:ielts_learning/data/sources/locals/practice_listening_storage.dart';
import 'package:ielts_learning/data/sources/remotes/practice_listening_remote.dart';
import 'package:ielts_learning/models/listening_practice_model.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

abstract interface class PracticeListeningRepository {
  Future<ApiResponse<List<CategoryPracticeListening>>> getCategories();
  Future<ApiResponse<List<SessionListeningPractice>>> getSessionsByCategoryId(
    int categoryId,
  );
  Future<ApiResponse<void>> submitAnswer(SubmitPracticeListening body);
}

@LazySingleton(as: PracticeListeningRepository)
class PracticeListeningRepositoryImpl implements PracticeListeningRepository {
  final PracticeListeningRemote _practiceListeningRemote;
  final PracticeListeningStorage _practiceListeningStorage;
  final Logger _logger;
  PracticeListeningRepositoryImpl(
    this._practiceListeningRemote,
    this._practiceListeningStorage,
    this._logger,
  );

  @override
  Future<ApiResponse<List<CategoryPracticeListening>>> getCategories() async {
    try {
      final List<CategoryPracticeListening> response;
      _logger.d(
        'Get categories from local: ${_practiceListeningStorage.getCategories()}',
      );
      _practiceListeningStorage.clearPracticeListening();
      final categoriesLocal = _practiceListeningStorage.getCategories();
      if (categoriesLocal.isEmpty) {
        response = await _practiceListeningRemote.getCategories();
        await _practiceListeningStorage.saveCategories(response);
      } else {
        response = categoriesLocal;
      }
      return ApiResponse.success(
        data: response,
        statusCode: 200,
        message: 'Get categories successful',
      );
    } catch (e) {
      return ApiResponse.failure(message: e.toString(), statusCode: 500);
    }
  }

  @override
  Future<ApiResponse<List<SessionListeningPractice>>> getSessionsByCategoryId(
    int categoryId,
  ) async {
    try {
      final List<SessionListeningPractice> response;

      final sessionsLocal = _practiceListeningStorage.getSessions(categoryId);
      if (sessionsLocal.isEmpty) {
        response = await _practiceListeningRemote.getSessionsByCategoryId(
          categoryId,
        );
        await _practiceListeningStorage.saveSessions(categoryId, response);
      } else {
        response = sessionsLocal;
      }
      return ApiResponse.success(
        data: response,
        statusCode: 200,
        message: 'Get sessions successful',
      );
    } catch (e) {
      return ApiResponse.failure(message: e.toString(), statusCode: 500);
    }
  }

  @override
  Future<ApiResponse<void>> submitAnswer(SubmitPracticeListening body) async {
    try {
      await _practiceListeningRemote.submitAnswer(body);

      // Update progress in local storage
      await _practiceListeningStorage.updateProgress(
        categoryId: body.categoryId,
        sessionId: body.sessionId,
        lessonId: body.lessonId,
        questionId: body.questionId,
      );

      return ApiResponse.success(
        data: null,
        statusCode: 200,
        message: 'Submit answer successful',
      );
    } catch (e) {
      return ApiResponse.failure(message: e.toString(), statusCode: 500);
    }
  }
}
