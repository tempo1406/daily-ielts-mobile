import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ielts_learning/data/sources/locals/study_time_storage.dart';
import 'package:ielts_learning/data/sources/locals/user_storage.dart';
import 'package:ielts_learning/models/study_time_model.dart';
import 'package:injectable/injectable.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:logger/logger.dart';

part 'study_time_bloc.freezed.dart';
part 'study_time_event.dart';
part 'study_time_state.dart';

@injectable
class StudyTimeBloc extends Bloc<StudyTimeEvent, StudyTimeState> {
  final StudyTimeStorage _studyTimeStorage;
  final UserStorage _userStorage;
  final Logger _logger;

  StudyTimeBloc(this._studyTimeStorage, this._userStorage, this._logger)
    : super(const StudyTimeState()) {
    on<StudyTimeEvent>((event, emit) async {
      switch (event) {
        case _LoadStudyTime _:
          await _onLoadStudyTime(emit);
          break;
        case _AddStudyTime _:
          await _onAddStudyTime(event, emit);
          break;
        case _ClearStudyTime _:
          await _onClearStudyTime(emit);
          break;
      }
    });
  }

  Future<void> _onLoadStudyTime(Emitter<StudyTimeState> emit) async {
    try {
      emit(state.copyWith(isLoading: true));

      final user = await _userStorage.getUser();
      if (user == null) {
        emit(state.copyWith(isLoading: false, errorMessage: 'User not found'));
        return;
      }

      // Load total study time
      var studyTime = await _studyTimeStorage.getStudyTime(user.id);
      if (studyTime == null) {
        // Initialize new study time for user
        studyTime = StudyTimeModel(
          userId: user.id,
          lastUpdated: DateTime.now(),
        );
        await _studyTimeStorage.saveStudyTime(studyTime);
      }

      // Load weekly study time
      var weeklyStudyTime = await _studyTimeStorage.getWeeklyStudyTime(user.id);
      if (weeklyStudyTime == null) {
        // Initialize new weekly study time
        weeklyStudyTime = WeeklyStudyTime(
          userId: user.id,
          weeklyMinutes: List.filled(7, 0),
          weekStartDate: _getWeekStartDate(DateTime.now()),
        );
        await _studyTimeStorage.saveWeeklyStudyTime(weeklyStudyTime);
      }

      emit(
        state.copyWith(
          isLoading: false,
          studyTime: studyTime,
          weeklyStudyTime: weeklyStudyTime,
          errorMessage: null,
        ),
      );

      _logger.d('Study time loaded: ${studyTime.toJson()}');
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to load study time: $e',
        ),
      );
      _logger.e('Exception in _onLoadStudyTime: $e');
    }
  }

  Future<void> _onAddStudyTime(
    _AddStudyTime event,
    Emitter<StudyTimeState> emit,
  ) async {
    try {
      final user = await _userStorage.getUser();
      if (user == null) {
        emit(state.copyWith(errorMessage: 'User not found'));
        return;
      }

      _logger.i('📝 ========================================');
      _logger.i('📝 ADDING STUDY TIME');
      _logger.i('📝 User: ${user.id}');
      _logger.i('📝 Skill: ${event.skill.name.toUpperCase()}');
      _logger.i('📝 Minutes to add: ${event.minutes}');
      _logger.i('📝 ========================================');

      var studyTime = state.studyTime;
      if (studyTime == null) {
        studyTime = StudyTimeModel(
          userId: user.id,
          lastUpdated: DateTime.now(),
        );
        _logger.i('📊 Created new study time record');
      }

      // Add time to specific skill
      final updatedStudyTime = studyTime.addTimeToSkill(
        event.skill,
        event.minutes,
      );

      _logger.i('📊 Updated totals:');
      _logger.i('   - Listening: ${updatedStudyTime.listeningMinutes} min');
      _logger.i('   - Reading: ${updatedStudyTime.readingMinutes} min');
      _logger.i('   - Writing: ${updatedStudyTime.writingMinutes} min');
      _logger.i('   - Speaking: ${updatedStudyTime.speakingMinutes} min');
      _logger.i(
        '   - TOTAL: ${updatedStudyTime.totalMinutes} min (${updatedStudyTime.totalHours.toStringAsFixed(1)} hours)',
      );

      // Save to storage
      await _studyTimeStorage.saveStudyTime(updatedStudyTime);
      _logger.i('💾 Saved total study time to storage');

      // Update weekly study time
      var weeklyStudyTime = state.weeklyStudyTime;
      if (weeklyStudyTime == null || !weeklyStudyTime.isCurrentWeek) {
        weeklyStudyTime = WeeklyStudyTime(
          userId: user.id,
          weeklyMinutes: List.filled(7, 0),
          weekStartDate: _getWeekStartDate(DateTime.now()),
        );
        _logger.i('📅 Created new weekly study time');
      }

      // Add to today's minutes
      final today = DateTime.now();
      final dayIndex = today.weekday - 1; // Monday = 0, Sunday = 6
      final dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      final updatedWeeklyMinutes = List<int>.from(
        weeklyStudyTime.weeklyMinutes,
      );

      // Ensure list has 7 elements
      while (updatedWeeklyMinutes.length < 7) {
        updatedWeeklyMinutes.add(0);
      }

      final oldDayMinutes = updatedWeeklyMinutes[dayIndex];
      updatedWeeklyMinutes[dayIndex] += event.minutes;

      _logger.i('📅 Weekly update:');
      _logger.i('   - Today: ${dayNames[dayIndex]}');
      _logger.i('   - Before: $oldDayMinutes min');
      _logger.i('   - After: ${updatedWeeklyMinutes[dayIndex]} min');
      _logger.i(
        '   - Week total: ${updatedWeeklyMinutes.fold(0, (a, b) => a + b)} min',
      );

      final updatedWeeklyStudyTime = weeklyStudyTime.copyWith(
        weeklyMinutes: updatedWeeklyMinutes,
      );

      await _studyTimeStorage.saveWeeklyStudyTime(updatedWeeklyStudyTime);
      _logger.i('💾 Saved weekly study time to storage');

      emit(
        state.copyWith(
          studyTime: updatedStudyTime,
          weeklyStudyTime: updatedWeeklyStudyTime,
          errorMessage: null,
        ),
      );

      _logger.i('✅ ========================================');
      _logger.i('✅ STUDY TIME SAVED SUCCESSFULLY');
      _logger.i('✅ ========================================');

      _logger.d(
        'Added ${event.minutes} minutes to ${event.skill.name}. '
        'Total: ${updatedStudyTime.totalMinutes} minutes',
      );
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to add study time: $e'));
      _logger.e('Exception in _onAddStudyTime: $e');
    }
  }

  Future<void> _onClearStudyTime(Emitter<StudyTimeState> emit) async {
    try {
      final user = await _userStorage.getUser();
      if (user == null) {
        emit(state.copyWith(errorMessage: 'User not found'));
        return;
      }

      await _studyTimeStorage.clearStudyTime(user.id);
      await _studyTimeStorage.clearWeeklyStudyTime(user.id);

      emit(
        state.copyWith(
          studyTime: null,
          weeklyStudyTime: null,
          errorMessage: null,
        ),
      );

      _logger.d('Study time cleared for user: ${user.id}');
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to clear study time: $e'));
      _logger.e('Exception in _onClearStudyTime: $e');
    }
  }

  DateTime _getWeekStartDate(DateTime date) {
    final weekday = date.weekday;
    return DateTime(
      date.year,
      date.month,
      date.day,
    ).subtract(Duration(days: weekday - 1));
  }
}
