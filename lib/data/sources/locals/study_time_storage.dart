import 'dart:convert';

import 'package:ielts_learning/models/study_time_model.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class StudyTimeStorage {
  Future<void> saveStudyTime(StudyTimeModel studyTime);
  Future<StudyTimeModel?> getStudyTime(String userId);
  Future<void> clearStudyTime(String userId);

  Future<void> saveWeeklyStudyTime(WeeklyStudyTime weeklyStudyTime);
  Future<WeeklyStudyTime?> getWeeklyStudyTime(String userId);
  Future<void> clearWeeklyStudyTime(String userId);
}

@LazySingleton(as: StudyTimeStorage)
class StudyTimeStorageImpl implements StudyTimeStorage {
  final SharedPreferences _sharedPreferences;

  static const String _studyTimePrefix = 'study_time_';
  static const String _weeklyStudyTimePrefix = 'weekly_study_time_';

  StudyTimeStorageImpl(this._sharedPreferences);

  // ========== Total Study Time ==========

  @override
  Future<void> saveStudyTime(StudyTimeModel studyTime) async {
    final key = '$_studyTimePrefix${studyTime.userId}';
    await _sharedPreferences.setString(key, jsonEncode(studyTime.toJson()));
  }

  @override
  Future<StudyTimeModel?> getStudyTime(String userId) async {
    final key = '$_studyTimePrefix$userId';
    final studyTimeJson = _sharedPreferences.getString(key);

    if (studyTimeJson == null) {
      return null;
    }

    return StudyTimeModel.fromJson(jsonDecode(studyTimeJson));
  }

  @override
  Future<void> clearStudyTime(String userId) async {
    final key = '$_studyTimePrefix$userId';
    await _sharedPreferences.remove(key);
  }

  // ========== Weekly Study Time ==========

  @override
  Future<void> saveWeeklyStudyTime(WeeklyStudyTime weeklyStudyTime) async {
    final key = '$_weeklyStudyTimePrefix${weeklyStudyTime.userId}';
    await _sharedPreferences.setString(
      key,
      jsonEncode(weeklyStudyTime.toJson()),
    );
  }

  @override
  Future<WeeklyStudyTime?> getWeeklyStudyTime(String userId) async {
    final key = '$_weeklyStudyTimePrefix$userId';
    final weeklyJson = _sharedPreferences.getString(key);

    if (weeklyJson == null) {
      return null;
    }

    final weeklyStudyTime = WeeklyStudyTime.fromJson(jsonDecode(weeklyJson));

    // Check if it's a new week, if yes, reset
    if (!weeklyStudyTime.isCurrentWeek) {
      // New week started, clear old data
      await clearWeeklyStudyTime(userId);
      return null;
    }

    return weeklyStudyTime;
  }

  @override
  Future<void> clearWeeklyStudyTime(String userId) async {
    final key = '$_weeklyStudyTimePrefix$userId';
    await _sharedPreferences.remove(key);
  }
}
