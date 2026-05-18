# 📚 Study Time Tracking - Integration Guide

## ✅ Đã Hoàn Thành

### 1. Core System
- ✅ `StudyTimeModel` - Model để lưu thời gian học theo skill
- ✅ `WeeklyStudyTime` - Model để lưu thời gian học theo tuần
- ✅ `StudyTimeStorage` - Local storage với SharedPreferences
- ✅ `StudyTimeBloc` - State management
- ✅ `StudyTimeTrackerService` - Service để track session

### 2. UI Integration
- ✅ `progress_screen.dart` - Hiển thị tổng thời gian học
- ✅ `skill_progress_section.dart` - Hiển thị thời gian học theo skill
- ✅ `weekly_activity_chart.dart` - Chart hiển thị hoạt động tuần
- ✅ `study_streak_card.dart` - Weekly goal progress
- ✅ `study_time_debug_panel.dart` - Debug panel để test

### 3. Dependency Injection
- ✅ Đã register trong `main.dart`
- ✅ StudyTimeBloc được provide globally
- ✅ Auto-load data khi app khởi động

## 🚀 Cách Tích Hợp Vào Practice Screens

### Bước 1: Import Dependencies

```dart
import 'package:ielts_learning/core/di/injection.dart';
import 'package:ielts_learning/core/services/study_time_tracker_service.dart';
import 'package:ielts_learning/models/study_time_model.dart';
import 'package:ielts_learning/screens/progress/bloc/study_time_bloc.dart';
```

### Bước 2: Thêm Tracker vào Practice Screen

#### Example: Listening Practice Screen

```dart
class ListeningPracticeScreen extends StatefulWidget {
  const ListeningPracticeScreen({super.key});

  @override
  State<ListeningPracticeScreen> createState() => _ListeningPracticeScreenState();
}

class _ListeningPracticeScreenState extends State<ListeningPracticeScreen> {
  late final StudyTimeTrackerService _tracker;

  @override
  void initState() {
    super.initState();
    
    // Get tracker service từ DI
    _tracker = getIt<StudyTimeTrackerService>();
    
    // Bắt đầu track khi user vào màn hình
    _tracker.startSession(SkillType.listening);
  }

  @override
  void dispose() {
    // Lưu thời gian học khi user thoát màn hình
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Listening Practice')),
      body: YourListeningContent(),
    );
  }
}
```

### Bước 3: Áp Dụng Cho Các Skill Khác

#### Reading Practice
```dart
_tracker.startSession(SkillType.reading);
```

#### Writing Practice
```dart
_tracker.startSession(SkillType.writing);
```

#### Speaking Practice
```dart
_tracker.startSession(SkillType.speaking);
```

## 📝 Các File Cần Tích Hợp

### 1. Listening Practice
- `lib/screens/practice/listening_practice/sessions_list_screen.dart`
- `lib/screens/practice/listening_practice/questions_list_screen.dart`
- `lib/screens/ielts_test/listening/listening_passage_screen.dart`

### 2. Reading Practice
- `lib/screens/practice/reading_practice/` (các screen trong folder này)
- `lib/screens/ielts_test/reading/reading_passage_screen.dart`

### 3. Writing Practice
- `lib/screens/practice/writing_practice/screens/sentence_writing_screen.dart`
- `lib/screens/practice/writing_practice/screens/paragraph_writing_screen.dart`
- `lib/screens/ielts_test/writing/writing_passage_screen.dart`

### 4. Speaking Practice
- Các screen speaking practice (nếu có)

## 🎯 Best Practices

### 1. Track Chính Xác
```dart
// ✅ ĐÚNG: Track khi user thực sự practice
@override
void initState() {
  super.initState();
  _tracker = getIt<StudyTimeTrackerService>();
  _tracker.startSession(SkillType.listening);
}

// ❌ SAI: Không track ở preview/result screen
// Chỉ track ở màn hình user thực sự làm bài
```

### 2. Handle Navigation
```dart
// Nếu user có thể navigate ra ngoài bằng back button
@override
Widget build(BuildContext context) {
  return WillPopScope(
    onWillPop: () async {
      _saveStudyTime();
      return true;
    },
    child: Scaffold(...),
  );
}

void _saveStudyTime() {
  final minutes = _tracker.endSession();
  if (minutes > 0) {
    context.read<StudyTimeBloc>().add(
      StudyTimeEvent.addStudyTime(
        skill: SkillType.listening,
        minutes: minutes,
      ),
    );
  }
}
```

### 3. Minimum Time Threshold
```dart
// Chỉ save nếu user học ít nhất 1 phút
final minutes = _tracker.endSession();
if (minutes >= 1) {
  context.read<StudyTimeBloc>().add(
    StudyTimeEvent.addStudyTime(
      skill: SkillType.listening,
      minutes: minutes,
    ),
  );
}
```

## 🧪 Testing

### 1. Sử dụng Debug Panel
- Mở Progress Screen
- Scroll xuống Debug Panel (màu vàng)
- Click các button để add thời gian test
- Xem data update real-time

### 2. Test Flow Thực Tế
1. Vào một practice screen (ví dụ: Listening)
2. Đợi vài phút
3. Thoát ra
4. Vào Progress Screen
5. Check xem thời gian đã được cập nhật chưa

### 3. Test Weekly Reset
1. Add study time vào các ngày khác nhau
2. Check weekly chart
3. Đợi sang tuần mới (hoặc clear data và test lại)

## 🔧 Troubleshooting

### Lỗi: "StudyTimeBloc not found"
**Giải pháp:** Đảm bảo screen của bạn nằm trong MaterialApp.router hoặc có access đến context với StudyTimeBloc

### Lỗi: "User not found"
**Giải pháp:** Đảm bảo user đã login và UserStorage có data

### Data không update
**Giải pháp:** 
1. Check xem `endSession()` có được gọi không
2. Check xem minutes > 0 không
3. Check logs để debug

## 📊 Data Flow

```
User vào Practice Screen
    ↓
startSession(SkillType)
    ↓
User practice (timer chạy)
    ↓
User thoát screen
    ↓
endSession() → return minutes
    ↓
Add to StudyTimeBloc
    ↓
Save to Local Storage
    ↓
Update UI (Progress Screen)
```

## 🎨 UI Components Đã Tích Hợp

1. **Overall Progress Card** - Hiển thị tổng giờ học
2. **Weekly Activity Chart** - Bar chart 7 ngày
3. **Study Streak Card** - Weekly goal với pie chart
4. **Skill Progress Section** - Thời gian học từng skill

## 📱 Screenshots Locations

- Progress Screen: `lib/screens/progress/progress_screen.dart`
- Debug Panel: Scroll xuống trong Progress Screen

## 🗑️ Xóa Debug Panel (Production)

Khi deploy production, xóa dòng này trong `progress_screen.dart`:

```dart
// XÓA DÒNG NÀY
const StudyTimeDebugPanel(),
const SizedBox(height: 16),
```

## 📚 Documentation

- Full docs: `lib/screens/progress/bloc/README.md`
- Model docs: Check comments trong `study_time_model.dart`
- Service docs: Check comments trong `study_time_tracker_service.dart`

## ✨ Next Steps

1. ✅ Tích hợp vào Listening Practice screens
2. ✅ Tích hợp vào Reading Practice screens  
3. ✅ Tích hợp vào Writing Practice screens
4. ✅ Tích hợp vào Speaking Practice screens
5. ⏳ Test thoroughly
6. ⏳ Remove debug panel
7. ⏳ Deploy to production

---

**Lưu ý:** Hệ thống này hoàn toàn local, không cần backend API. Data được lưu trong SharedPreferences theo userId.
