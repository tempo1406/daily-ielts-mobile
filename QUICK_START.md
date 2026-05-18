# ⚡ Quick Start - Study Time Tracking

## 🎯 Đã Làm Gì?

Tạo hệ thống tracking thời gian học theo từng skill (Listening, Reading, Writing, Speaking) với:
- ✅ Local storage (SharedPreferences)
- ✅ Lưu theo userId
- ✅ Tự động reset weekly data
- ✅ UI đã tích hợp vào Progress Screen

## 🧪 Test Ngay (1 phút)

1. **Run app**
   ```bash
   flutter run
   ```

2. **Vào Progress Screen** (tab thứ 4 từ trái)

3. **Scroll xuống** → Thấy **Debug Panel màu vàng**

4. **Click button** "Listening +30m" hoặc "Reading +30m"

5. **Xem kết quả** update ngay:
   - Overall Progress Card → Tổng giờ học
   - Weekly Chart → Bar chart 7 ngày
   - Skill Progress → Giờ từng skill

## 🚀 Tích Hợp Vào Practice Screen (2 phút)

### Bước 1: Import
```dart
import 'package:ielts_learning/core/di/injection.dart';
import 'package:ielts_learning/core/services/study_time_tracker_service.dart';
import 'package:ielts_learning/models/study_time_model.dart';
import 'package:ielts_learning/screens/progress/bloc/study_time_bloc.dart';
```

### Bước 2: Add Tracker
```dart
class YourPracticeScreen extends StatefulWidget {
  @override
  State<YourPracticeScreen> createState() => _YourPracticeScreenState();
}

class _YourPracticeScreenState extends State<YourPracticeScreen> {
  late final StudyTimeTrackerService _tracker;

  @override
  void initState() {
    super.initState();
    _tracker = getIt<StudyTimeTrackerService>();
    _tracker.startSession(SkillType.listening); // hoặc reading, writing, speaking
  }

  @override
  void dispose() {
    final minutes = _tracker.endSession();
    if (minutes > 0) {
      context.read<StudyTimeBloc>().add(
        StudyTimeEvent.addStudyTime(
          skill: SkillType.listening,
          minutes: minutes,
        ),
      );
    }
    super.dispose();
  }
}
```

### Bước 3: Done! 🎉

## 📁 Files Quan Trọng

- **Model:** `lib/models/study_time_model.dart`
- **Bloc:** `lib/screens/progress/bloc/study_time_bloc.dart`
- **Service:** `lib/core/services/study_time_tracker_service.dart`
- **Storage:** `lib/data/sources/locals/study_time_storage.dart`

## 📚 Docs Đầy Đủ

- `lib/screens/progress/bloc/README.md` - Chi tiết
- `STUDY_TIME_INTEGRATION_GUIDE.md` - Hướng dẫn tích hợp
- `STUDY_TIME_SUMMARY.md` - Tổng quan

## 🗑️ Xóa Debug Panel (Production)

Trong `lib/screens/progress/progress_screen.dart`, xóa:
```dart
const StudyTimeDebugPanel(),
const SizedBox(height: 16),
```

## ✅ Checklist

- [x] Core system hoàn thành
- [x] UI integration hoàn thành
- [x] Debug panel để test
- [ ] Tích hợp vào Listening screens
- [ ] Tích hợp vào Reading screens
- [ ] Tích hợp vào Writing screens
- [ ] Tích hợp vào Speaking screens
- [ ] Xóa debug panel

---

**Thời gian:** ~5 phút để test, ~2 phút để tích hợp mỗi screen
