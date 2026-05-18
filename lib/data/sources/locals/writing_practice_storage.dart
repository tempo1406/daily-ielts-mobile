import 'dart:convert';

import 'package:ielts_learning/models/writing_practice_model.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class WritingPracticeStorage {
  List<WritingCategory>? getCategories(
    String type,
    String level, {
    String? category,
  });

  Future<void> setCategories(
    String type,
    String level,
    List<WritingCategory> categories, {
    String? category,
  });

  Future<void> clearCategories();

  List<WritingExerciseListItem>? getExerciseList(int categoryId);

  Future<void> setExerciseList(
    int categoryId,
    List<WritingExerciseListItem> exercises,
  );

  Future<void> clearExerciseList(int categoryId);

  Future<void> clearAllExerciseLists();

  WritingExerciseDetail? getExerciseDetail(int exerciseId);

  Future<void> setExerciseDetail(int exerciseId, WritingExerciseDetail detail);

  Future<void> clearExerciseDetail(int exerciseId);

  Future<void> clearAllExerciseDetails();

  WritingUserProgress? getUserProgress(int exerciseId);

  Future<void> setUserProgress(int exerciseId, WritingUserProgress progress);

  Future<void> clearUserProgress(int exerciseId);

  Future<void> clearAllUserProgress();

  String? getDraftTranslation(int exerciseId, int segmentIndex);

  Future<void> setDraftTranslation(
    int exerciseId,
    int segmentIndex,
    String translation,
  );

  Future<void> clearDraftTranslation(int exerciseId, int segmentIndex);

  Future<void> clearAllDraftsForExercise(int exerciseId);

  Future<void> clearAllDrafts();

  DateTime? getLastSyncTime(String key);

  Future<void> setLastSyncTime(String key);

  Future<void> clearLastSyncTime(String key);

  Future<void> clearAllSyncTimes();

  Future<void> clearAllCache();
}

@LazySingleton(as: WritingPracticeStorage)
class WritingPracticeStorageImpl implements WritingPracticeStorage {
  final SharedPreferences _prefs;

  WritingPracticeStorageImpl(this._prefs);

  static String _categoriesKey(String type, String level, {String? category}) =>
      'writing_categories_${type}_${level}_${category ?? 'all'}';

  static String _exerciseListKey(int categoryId) =>
      'writing_exercises_$categoryId';

  static String _exerciseDetailKey(int exerciseId) =>
      'writing_exercise_detail_$exerciseId';

  static String _userProgressKey(int exerciseId) =>
      'writing_progress_$exerciseId';

  static String _draftKey(int exerciseId, int segmentIndex) =>
      'writing_draft_${exerciseId}_$segmentIndex';

  static String _syncTimeKey(String key) => 'sync_time_$key';

  @override
  List<WritingCategory>? getCategories(
    String type,
    String level, {
    String? category,
  }) {
    final key = _categoriesKey(type, level, category: category);
    final json = _prefs.getString(key);
    if (json == null) return null;

    try {
      final List<dynamic> decoded = jsonDecode(json);
      return decoded.map((e) => WritingCategory.fromJson(e)).toList();
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> setCategories(
    String type,
    String level,
    List<WritingCategory> categories, {
    String? category,
  }) async {
    final key = _categoriesKey(type, level, category: category);
    final json = jsonEncode(categories.map((e) => e.toJson()).toList());
    await _prefs.setString(key, json);
  }

  @override
  Future<void> clearCategories() async {
    final keys = _prefs.getKeys().where(
      (k) => k.startsWith('writing_categories_'),
    );
    for (final key in keys) {
      await _prefs.remove(key);
    }
  }

  @override
  List<WritingExerciseListItem>? getExerciseList(int categoryId) {
    final key = _exerciseListKey(categoryId);
    final json = _prefs.getString(key);
    if (json == null) return null;

    try {
      final List<dynamic> decoded = jsonDecode(json);
      return decoded.map((e) => WritingExerciseListItem.fromJson(e)).toList();
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> setExerciseList(
    int categoryId,
    List<WritingExerciseListItem> exercises,
  ) async {
    final key = _exerciseListKey(categoryId);
    final json = jsonEncode(exercises.map((e) => e.toJson()).toList());
    await _prefs.setString(key, json);
  }

  @override
  Future<void> clearExerciseList(int categoryId) async {
    final key = _exerciseListKey(categoryId);
    await _prefs.remove(key);
  }

  @override
  Future<void> clearAllExerciseLists() async {
    final keys = _prefs.getKeys().where(
      (k) => k.startsWith('writing_exercises_'),
    );
    for (final key in keys) {
      await _prefs.remove(key);
    }
  }

  @override
  WritingExerciseDetail? getExerciseDetail(int exerciseId) {
    final key = _exerciseDetailKey(exerciseId);
    final json = _prefs.getString(key);
    if (json == null) return null;

    try {
      return WritingExerciseDetail.fromJson(jsonDecode(json));
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> setExerciseDetail(
    int exerciseId,
    WritingExerciseDetail detail,
  ) async {
    final key = _exerciseDetailKey(exerciseId);
    final json = jsonEncode(detail.toJson());
    await _prefs.setString(key, json);
  }

  @override
  Future<void> clearExerciseDetail(int exerciseId) async {
    final key = _exerciseDetailKey(exerciseId);
    await _prefs.remove(key);
  }

  @override
  Future<void> clearAllExerciseDetails() async {
    final keys = _prefs.getKeys().where(
      (k) => k.startsWith('writing_exercise_detail_'),
    );
    for (final key in keys) {
      await _prefs.remove(key);
    }
  }

  @override
  WritingUserProgress? getUserProgress(int exerciseId) {
    final key = _userProgressKey(exerciseId);
    final json = _prefs.getString(key);
    if (json == null) return null;

    try {
      return WritingUserProgress.fromJson(jsonDecode(json));
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> setUserProgress(
    int exerciseId,
    WritingUserProgress progress,
  ) async {
    final key = _userProgressKey(exerciseId);
    final json = jsonEncode(progress.toJson());
    await _prefs.setString(key, json);
  }

  @override
  Future<void> clearUserProgress(int exerciseId) async {
    final key = _userProgressKey(exerciseId);
    await _prefs.remove(key);
  }

  @override
  Future<void> clearAllUserProgress() async {
    final keys = _prefs.getKeys().where(
      (k) => k.startsWith('writing_progress_'),
    );
    for (final key in keys) {
      await _prefs.remove(key);
    }
  }

  @override
  String? getDraftTranslation(int exerciseId, int segmentIndex) {
    final key = _draftKey(exerciseId, segmentIndex);
    return _prefs.getString(key);
  }

  @override
  Future<void> setDraftTranslation(
    int exerciseId,
    int segmentIndex,
    String translation,
  ) async {
    final key = _draftKey(exerciseId, segmentIndex);
    await _prefs.setString(key, translation);
  }

  @override
  Future<void> clearDraftTranslation(int exerciseId, int segmentIndex) async {
    final key = _draftKey(exerciseId, segmentIndex);
    await _prefs.remove(key);
  }

  @override
  Future<void> clearAllDraftsForExercise(int exerciseId) async {
    final keys = _prefs.getKeys().where(
      (k) => k.startsWith('writing_draft_${exerciseId}_'),
    );
    for (final key in keys) {
      await _prefs.remove(key);
    }
  }

  @override
  Future<void> clearAllDrafts() async {
    final keys = _prefs.getKeys().where((k) => k.startsWith('writing_draft_'));
    for (final key in keys) {
      await _prefs.remove(key);
    }
  }

  @override
  DateTime? getLastSyncTime(String key) {
    final syncKey = _syncTimeKey(key);
    final timestamp = _prefs.getInt(syncKey);
    if (timestamp == null) return null;

    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }

  @override
  Future<void> setLastSyncTime(String key) async {
    final syncKey = _syncTimeKey(key);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    await _prefs.setInt(syncKey, timestamp);
  }

  @override
  Future<void> clearLastSyncTime(String key) async {
    final syncKey = _syncTimeKey(key);
    await _prefs.remove(syncKey);
  }

  @override
  Future<void> clearAllSyncTimes() async {
    final keys = _prefs.getKeys().where((k) => k.startsWith('sync_time_'));
    for (final key in keys) {
      await _prefs.remove(key);
    }
  }

  @override
  Future<void> clearAllCache() async {
    await clearCategories();
    await clearAllExerciseLists();
    await clearAllExerciseDetails();
    await clearAllUserProgress();
    await clearAllDrafts();
    await clearAllSyncTimes();
  }
}
