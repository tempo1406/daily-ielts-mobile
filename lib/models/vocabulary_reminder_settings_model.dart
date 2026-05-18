import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ielts_learning/models/enums/vocabulary_type.dart';

part 'vocabulary_reminder_settings_model.freezed.dart';
part 'vocabulary_reminder_settings_model.g.dart';

@freezed
sealed class VocabularyReminderSettings with _$VocabularyReminderSettings {
  const factory VocabularyReminderSettings({
    /// Bật/tắt tính năng nhắc từ vựng
    @Default(false) bool isEnabled,

    /// Khoảng thời gian giữa các lần nhắc (phút)
    @Default(30) int intervalMinutes,

    /// Giờ bắt đầu nhắc (0-23)
    @Default(8) int startHour,

    /// Giờ kết thúc nhắc (0-23)
    @Default(22) int endHour,

    /// Danh sách ID của các vocabulary list được chọn (empty = all lists)
    @Default([]) List<String> selectedVocabularyListIds,

    /// Các trạng thái từ vựng muốn nhắc (learning, learned, all)
    @Default(VocabularyStatusEnum.all) VocabularyStatusEnum selectedStatus,

    /// Số lượng từ vựng tối đa hiển thị trong mỗi notification
    @Default(1) int maxWordsPerNotification,
  }) = _VocabularyReminderSettings;

  const VocabularyReminderSettings._();

  factory VocabularyReminderSettings.fromJson(Map<String, dynamic> json) =>
      _$VocabularyReminderSettingsFromJson(json);

  /// Kiểm tra có nằm trong khung giờ nhắc nhở không
  bool isWithinActiveHours(DateTime time) {
    final hour = time.hour;

    // Trường hợp start < end: 8h -> 22h
    if (startHour < endHour) {
      return hour >= startHour && hour < endHour;
    }

    // Trường hợp start > end: 22h -> 8h (qua đêm)
    if (startHour > endHour) {
      return hour >= startHour || hour < endHour;
    }

    // Trường hợp start == end: không có giới hạn hoặc cả ngày
    return true;
  }

  /// Kiểm tra có cần filter theo vocabulary list không
  bool get hasSelectedLists => selectedVocabularyListIds.isNotEmpty;
}
