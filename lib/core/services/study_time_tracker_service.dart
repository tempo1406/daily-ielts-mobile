import 'dart:async';
import 'package:ielts_learning/models/study_time_model.dart';
import 'package:ielts_learning/screens/progress/bloc/study_time_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

/// Service để track thời gian học của user
/// Sử dụng khi user bắt đầu và kết thúc một session học
@LazySingleton()
class StudyTimeTrackerService {
  final Logger _logger;

  DateTime? _sessionStartTime;
  SkillType? _currentSkill;
  Timer? _autoSaveTimer;

  StudyTimeTrackerService(this._logger);

  /// Bắt đầu tracking session học
  void startSession(SkillType skill) {
    if (_sessionStartTime != null) {
      _logger.w('⚠️ Session already started. Ending previous session first.');
      endSession();
    }

    _sessionStartTime = DateTime.now();
    _currentSkill = skill;

    _logger.i('========================================');
    _logger.i('STARTED STUDY SESSION');
    _logger.i('Skill: ${skill.name.toUpperCase()}');
    _logger.i('Start time: ${_sessionStartTime!.toIso8601String()}');
    _logger.i('========================================');

    // Auto-save every 5 minutes
    _autoSaveTimer?.cancel();
    _autoSaveTimer = Timer.periodic(
      const Duration(minutes: 5),
      (_) => _autoSave(),
    );
  }

  /// Kết thúc session và lưu thời gian học
  int endSession() {
    if (_sessionStartTime == null || _currentSkill == null) {
      _logger.w('No active session to end');
      return 0;
    }

    final endTime = DateTime.now();
    final duration = endTime.difference(_sessionStartTime!);
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds;

    _logger.i('========================================');
    _logger.i('ENDED STUDY SESSION');
    _logger.i('Skill: ${_currentSkill!.name.toUpperCase()}');
    _logger.i('Start time: ${_sessionStartTime!.toIso8601String()}');
    _logger.i('End time: ${endTime.toIso8601String()}');
    _logger.i('Duration: $minutes minutes ($seconds seconds)');
    _logger.i('========================================');

    // Cancel auto-save timer
    _autoSaveTimer?.cancel();
    _autoSaveTimer = null;

    // Reset session
    final skill = _currentSkill;
    _sessionStartTime = null;
    _currentSkill = null;

    if (minutes > 0) {
      _logger.i('Will save $minutes minutes for ${skill!.name}');
    } else {
      _logger.w('Session too short (< 1 minute), not saving');
    }

    return minutes;
  }

  /// Lấy thời gian học hiện tại (chưa save)
  int getCurrentSessionMinutes() {
    if (_sessionStartTime == null) return 0;
    final minutes = DateTime.now().difference(_sessionStartTime!).inMinutes;
    _logger.d(
      'Current session: $minutes minutes (${_currentSkill?.name ?? "unknown"})',
    );
    return minutes;
  }

  /// Auto-save progress (called every 5 minutes)
  void _autoSave() {
    if (_sessionStartTime == null || _currentSkill == null) return;

    final minutes = getCurrentSessionMinutes();
    if (minutes > 0) {
      _logger.i('========================================');
      _logger.i('AUTO-SAVE CHECKPOINT');
      _logger.i('Skill: ${_currentSkill!.name.toUpperCase()}');
      _logger.i('Current duration: $minutes minutes');
      _logger.i('Session still active...');
      _logger.i('========================================');
    }
  }

  /// Check if session is active
  bool get isSessionActive => _sessionStartTime != null;

  /// Get current skill being studied
  SkillType? get currentSkill => _currentSkill;

  /// Dispose resources
  void dispose() {
    _autoSaveTimer?.cancel();
    _autoSaveTimer = null;
  }
}

/// Extension để dễ dàng add study time vào bloc
extension StudyTimeTrackerExtension on StudyTimeBloc {
  /// Track và save study time từ tracker service
  void saveSessionTime(StudyTimeTrackerService tracker) {
    final minutes = tracker.endSession();
    if (minutes > 0 && tracker.currentSkill != null) {
      add(
        StudyTimeEvent.addStudyTime(
          skill: tracker.currentSkill!,
          minutes: minutes,
        ),
      );
    }
  }
}
