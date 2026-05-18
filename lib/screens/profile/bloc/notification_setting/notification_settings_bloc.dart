import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ielts_learning/core/services/notification/notification_manager.dart';
import 'package:ielts_learning/models/enums/notification_type.dart';
import 'package:ielts_learning/models/notification_settings_model.dart';
import 'package:ielts_learning/models/vocabulary_reminder_settings_model.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

part 'notification_settings_bloc.freezed.dart';
part 'notification_settings_event.dart';
part 'notification_settings_state.dart';

@injectable
class NotificationSettingsBloc
    extends Bloc<NotificationSettingsEvent, NotificationSettingsState> {
  final NotificationManager _notificationManager;
  final Logger _logger;
  Timer? _debounceTimer;

  NotificationSettingsBloc(this._notificationManager, this._logger)
    : super(const NotificationSettingsState()) {
    on<_LoadSettings>(_onLoadSettings);
    on<_UpdateSettings>(_onUpdateSettings);
    on<_UpdateSettingsOptimistic>(_onUpdateSettingsOptimistic);
    on<_ToggleNotifications>(_onToggleNotifications);
    on<_ToggleDailyReminder>(_onToggleDailyReminder);
    on<_ToggleStreak>(_onToggleStreak);
    on<_ToggleAchievement>(_onToggleAchievement);
    on<_ToggleNewContent>(_onToggleNewContent);
    on<_TogglePractice>(_onTogglePractice);
    on<_ToggleExam>(_onToggleExam);
    on<_TogglePromotional>(_onTogglePromotional);
    on<_UpdateReminderTime>(_onUpdateReminderTime);
    on<_UpdateVocabularyReminder>(_onUpdateVocabularyReminder);
    on<_ResetToDefault>(_onResetToDefault);
    on<_TestNotifications>(_onTestNotifications);
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    return super.close();
  }

  Future<void> _onLoadSettings(
    _LoadSettings event,
    Emitter<NotificationSettingsState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      final settings = await _notificationManager.getSettings();
      emit(
        state.copyWith(
          isLoading: false,
          settings: settings,
          errorMessage: null,
        ),
      );
    } catch (e) {
      _logger.e('Error loading notification settings: $e');
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to load settings',
        ),
      );
    }
  }

  Future<void> _onUpdateSettings(
    _UpdateSettings event,
    Emitter<NotificationSettingsState> emit,
  ) async {
    if (state.settings == null) return;

    // Cancel previous debounce timer
    _debounceTimer?.cancel();

    // Update UI immediately (optimistic update)
    emit(state.copyWith(settings: event.settings, errorMessage: null));

    // Debounce: Wait 500ms before actually saving and applying
    _debounceTimer = Timer(const Duration(milliseconds: 500), () async {
      try {
        // Save and apply settings in background
        await _notificationManager.updateSettings(event.settings);

        // Don't show success message for better UX
        _logger.d('Settings saved and applied successfully');
      } catch (e) {
        _logger.e('Error updating notification settings: $e');
        // Only show error if something went wrong
        if (!isClosed) {
          add(const NotificationSettingsEvent.loadSettings());
        }
      }
    });
  }

  Future<void> _onUpdateSettingsOptimistic(
    _UpdateSettingsOptimistic event,
    Emitter<NotificationSettingsState> emit,
  ) async {
    if (state.settings == null) return;

    // Immediate UI update only, no saving
    emit(state.copyWith(settings: event.settings, errorMessage: null));

    // Schedule the actual save/apply after user stops interacting
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 800), () async {
      try {
        await _notificationManager.updateSettings(event.settings);
        _logger.d('Settings saved in background');
      } catch (e) {
        _logger.e('Error saving settings: $e');
      }
    });
  }

  Future<void> _onToggleNotifications(
    _ToggleNotifications event,
    Emitter<NotificationSettingsState> emit,
  ) async {
    if (state.settings == null) return;

    final updatedSettings = state.settings!.copyWith(isEnabled: event.enabled);
    add(NotificationSettingsEvent.updateSettings(updatedSettings));
  }

  Future<void> _onToggleDailyReminder(
    _ToggleDailyReminder event,
    Emitter<NotificationSettingsState> emit,
  ) async {
    if (state.settings == null) return;

    final updatedSettings = state.settings!.copyWith(
      isDailyReminderEnabled: event.enabled,
    );
    add(NotificationSettingsEvent.updateSettings(updatedSettings));
  }

  Future<void> _onToggleStreak(
    _ToggleStreak event,
    Emitter<NotificationSettingsState> emit,
  ) async {
    if (state.settings == null) return;

    final updatedSettings = state.settings!.copyWith(
      isStreakEnabled: event.enabled,
    );
    add(NotificationSettingsEvent.updateSettings(updatedSettings));
  }

  Future<void> _onToggleAchievement(
    _ToggleAchievement event,
    Emitter<NotificationSettingsState> emit,
  ) async {
    if (state.settings == null) return;

    final updatedSettings = state.settings!.copyWith(
      isAchievementEnabled: event.enabled,
    );
    add(NotificationSettingsEvent.updateSettings(updatedSettings));
  }

  Future<void> _onToggleNewContent(
    _ToggleNewContent event,
    Emitter<NotificationSettingsState> emit,
  ) async {
    if (state.settings == null) return;

    final updatedSettings = state.settings!.copyWith(
      isNewContentEnabled: event.enabled,
    );
    add(NotificationSettingsEvent.updateSettings(updatedSettings));
  }

  Future<void> _onTogglePractice(
    _TogglePractice event,
    Emitter<NotificationSettingsState> emit,
  ) async {
    if (state.settings == null) return;

    final updatedSettings = state.settings!.copyWith(
      isPracticeEnabled: event.enabled,
    );
    add(NotificationSettingsEvent.updateSettings(updatedSettings));
  }

  Future<void> _onToggleExam(
    _ToggleExam event,
    Emitter<NotificationSettingsState> emit,
  ) async {
    if (state.settings == null) return;

    final updatedSettings = state.settings!.copyWith(
      isExamEnabled: event.enabled,
    );
    add(NotificationSettingsEvent.updateSettings(updatedSettings));
  }

  Future<void> _onTogglePromotional(
    _TogglePromotional event,
    Emitter<NotificationSettingsState> emit,
  ) async {
    if (state.settings == null) return;

    final updatedSettings = state.settings!.copyWith(
      isPromotionalEnabled: event.enabled,
    );
    add(NotificationSettingsEvent.updateSettings(updatedSettings));
  }

  Future<void> _onUpdateReminderTime(
    _UpdateReminderTime event,
    Emitter<NotificationSettingsState> emit,
  ) async {
    if (state.settings == null) return;

    final updatedSettings = state.settings!.copyWith(
      reminderTime: event.time,
      customHour: event.customHour ?? state.settings!.customHour,
      customMinute: event.customMinute ?? state.settings!.customMinute,
    );
    add(NotificationSettingsEvent.updateSettings(updatedSettings));
  }

  Future<void> _onUpdateVocabularyReminder(
    _UpdateVocabularyReminder event,
    Emitter<NotificationSettingsState> emit,
  ) async {
    if (state.settings == null) return;

    final updatedSettings = state.settings!.copyWith(
      vocabularyReminder: event.vocabularyReminder,
    );
    add(NotificationSettingsEvent.updateSettings(updatedSettings));
  }

  Future<void> _onResetToDefault(
    _ResetToDefault event,
    Emitter<NotificationSettingsState> emit,
  ) async {
    emit(state.copyWith(isSaving: true, errorMessage: null));

    try {
      await _notificationManager.resetSettings();
      final settings = await _notificationManager.getSettings();
      emit(
        state.copyWith(
          isSaving: false,
          settings: settings,
          successMessage: 'Settings reset to default',
          errorMessage: null,
        ),
      );

      // Clear success message after 2 seconds
      await Future.delayed(const Duration(seconds: 2));
      emit(state.copyWith(successMessage: null));
    } catch (e) {
      _logger.e('Error resetting notification settings: $e');
      emit(
        state.copyWith(
          isSaving: false,
          errorMessage: 'Failed to reset settings',
        ),
      );
    }
  }

  Future<void> _onTestNotifications(
    _TestNotifications event,
    Emitter<NotificationSettingsState> emit,
  ) async {
    try {
      await _notificationManager.scheduleTestNotifications(
        intervalSeconds: event.intervalSeconds,
        count: event.count,
      );
      emit(
        state.copyWith(
          successMessage:
              '${event.count} test notifications scheduled! (every ${event.intervalSeconds}s)',
          errorMessage: null,
        ),
      );

      // Clear success message after 3 seconds
      await Future.delayed(const Duration(seconds: 3));
      emit(state.copyWith(successMessage: null));
    } catch (e) {
      _logger.e('Error testing notifications: $e');
      emit(
        state.copyWith(errorMessage: 'Failed to schedule test notifications'),
      );
    }
  }
}
