import 'dart:convert';

import 'package:ielts_learning/models/listening_practice_model.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class PracticeListeningStorage {
  Future<void> saveCategories(List<CategoryPracticeListening> categories);
  List<CategoryPracticeListening> getCategories();
  Future<void> saveSessions(
    int categoryId,
    List<SessionListeningPractice> sessions,
  );
  List<SessionListeningPractice> getSessions(int categoryId);
  Future<void> updateProgress({
    required int categoryId,
    required int sessionId,
    required int lessonId,
    required int questionId,
  });
  Future<void> clearPracticeListening();
}

@LazySingleton(as: PracticeListeningStorage)
class PracticeListeningStorageImpl implements PracticeListeningStorage {
  final SharedPreferences _sharedPreferences;

  PracticeListeningStorageImpl(this._sharedPreferences);

  @override
  Future<void> saveCategories(
    List<CategoryPracticeListening> categories,
  ) async {
    await _sharedPreferences.setString(
      'practice_listening_categories',
      jsonEncode(categories.map((e) => e.toJson()).toList()),
    );
  }

  @override
  List<CategoryPracticeListening> getCategories() {
    final categories = _sharedPreferences.getString(
      'practice_listening_categories',
    );
    return categories != null
        ? (jsonDecode(categories) as List)
            .map((e) => CategoryPracticeListening.fromJson(e))
            .toList()
        : [];
  }

  @override
  Future<void> saveSessions(
    int categoryId,
    List<SessionListeningPractice> sessions,
  ) async {
    await _sharedPreferences.setString(
      'practice_listening_sessions_$categoryId',
      jsonEncode(sessions.map((e) => e.toJson()).toList()),
    );
  }

  @override
  List<SessionListeningPractice> getSessions(int categoryId) {
    final sessions = _sharedPreferences.getString(
      'practice_listening_sessions_$categoryId',
    );
    return sessions != null
        ? (jsonDecode(sessions) as List)
            .map((e) => SessionListeningPractice.fromJson(e))
            .toList()
        : [];
  }

  @override
  Future<void> updateProgress({
    required int categoryId,
    required int sessionId,
    required int lessonId,
    required int questionId,
  }) async {
    // Get sessions for this category
    final sessions = getSessions(categoryId);
    if (sessions.isEmpty) return;

    // Find and update the lesson progress
    final updatedSessions =
        sessions.map((session) {
          if (session.id == sessionId) {
            final updatedLessons =
                session.lessonsListening.map((lesson) {
                  if (lesson.id == lessonId) {
                    // Mark the question as answered
                    final updatedQuestions =
                        lesson.lessonDetailListening.questionsListening.map((
                          question,
                        ) {
                          if (question.id == questionId) {
                            return question.copyWith(isAnswered: true);
                          }
                          return question;
                        }).toList();

                    // Update lesson detail with updated questions
                    final updatedLessonDetail = lesson.lessonDetailListening
                        .copyWith(questionsListening: updatedQuestions);

                    // Calculate progress
                    final totalQuestions = updatedQuestions.length;
                    final answeredQuestions =
                        updatedQuestions.where((q) => q.isAnswered).length;
                    final newProgress =
                        totalQuestions > 0
                            ? (answeredQuestions / totalQuestions) * 100
                            : 0.0;

                    // Update lesson with new progress and questions
                    return lesson.copyWith(
                      progressLesson: newProgress,
                      lessonDetailListening: updatedLessonDetail,
                    );
                  }
                  return lesson;
                }).toList();

            // Calculate session progress based on all lessons
            final totalLessonProgress = updatedLessons.fold<double>(
              0.0,
              (sum, lesson) => sum + lesson.progressLesson,
            );
            final avgSessionProgress =
                updatedLessons.isNotEmpty
                    ? totalLessonProgress / updatedLessons.length
                    : 0.0;

            // Update session with new lessons and progress
            return session.copyWith(
              lessonsListening: updatedLessons,
              progressSession: avgSessionProgress,
            );
          }
          return session;
        }).toList();

    // Save updated sessions
    await saveSessions(categoryId, updatedSessions);

    // Update category progress
    final categories = getCategories();
    final updatedCategories =
        categories.map((category) {
          if (category.id == categoryId) {
            // Get all sessions for this category
            final allSessions = getSessions(categoryId);

            // Calculate category progress based on all sessions
            final totalSessionProgress = allSessions.fold<double>(
              0.0,
              (sum, session) => sum + session.progressSession,
            );
            final avgCategoryProgress =
                allSessions.isNotEmpty
                    ? totalSessionProgress / allSessions.length
                    : 0.0;

            return category.copyWith(progressCategory: avgCategoryProgress);
          }
          return category;
        }).toList();

    // Save updated categories
    await saveCategories(updatedCategories);
  }

  @override
  Future<void> clearPracticeListening() async {
    final categories = getCategories();
    for (final category in categories) {
      await _sharedPreferences.remove(
        'practice_listening_sessions_${category.id}',
      );
    }
    await _sharedPreferences.remove('practice_listening_categories');
  }
}
