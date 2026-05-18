part of 'notification_settings_bloc.dart';

@freezed
sealed class NotificationSettingsState with _$NotificationSettingsState {
  const factory NotificationSettingsState({
    @Default(true) bool isLoading,
    @Default(false) bool isSaving,
    NotificationSettings? settings,
    String? errorMessage,
    String? successMessage,
  }) = _NotificationSettingsState;
}

