# Study Time Tracking System

Hệ thống tracking thời gian học theo từng skill (Listening, Reading, Writing, Speaking).

## 📁 Files

- `study_time_bloc.dart` - Bloc quản lý state
- `study_time_event.dart` - Events
- `study_time_state.dart` - State
- `study_time_model.dart` - Model (trong `lib/models/`)
- `study_time_storage.dart` - Local storage (trong `lib/data/sources/locals/`)
- `study_time_tracker_service.dart` - Service để track session (trong `lib/core/services/`)

## 🚀 Cách Sử Dụng

### 1. Load Study Time Data

Trong `initState()` của screen:

```dart
@override
void initState() {
  super.initState();
  context.read<StudyTimeBloc>().add(const StudyTimeEvent.loadStudyTime());
}
```

### 2. Track Study Time Khi User Practice

#### Option A: Sử dụng StudyTimeTrackerService (Recommended)

```dart
class ListeningPracticeScreen extends StatefulWidget {
  @override
  State<ListeningPracticeScreen> createState() => _ListeningPracticeScreenState();
}

class _ListeningPracticeScreenState extends State<ListeningPracticeScreen> {
  late final StudyTimeTrackerService _tracker;

  @override
  void initState() {
    super.initState();
    _tracker = getIt<StudyTimeTrackerService>();
    
    // Bắt đầu track khi vào màn hình
    _tracker.startSession(SkillType.listening);
  }

  @override
  void dispose() {
    // Lưu thời gian học khi thoát màn hình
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

#### Option B: Manual Tracking

```dart
DateTime? _startTime;

@override
void initState() {
  super.initState();
  _startTime = DateTime.now();
}

@override
void dispose() {
  if (_startTime != null) {
    final duration = DateTime.now().difference(_startTime!);
    final minutes = duration.inMinutes;
    
    if (minutes > 0) {
      context.read<StudyTimeBloc>().add(
        StudyTimeEvent.addStudyTime(
          skill: SkillType.listening, // hoặc reading, writing, speaking
          minutes: minutes,
        ),
      );
    }
  }
  super.dispose();
}
```

### 3. Hiển Thị Study Time Data

```dart
BlocBuilder<StudyTimeBloc, StudyTimeState>(
  builder: (context, state) {
    if (state.isLoading) {
      return CircularProgressIndicator();
    }

    final studyTime = state.studyTime;
    if (studyTime == null) {
      return Text('No study time data');
    }

    return Column(
      children: [
        Text('Total: ${studyTime.totalHours.toStringAsFixed(1)} hours'),
        Text('Listening: ${studyTime.getHoursForSkill(SkillType.listening).toStringAsFixed(1)}h'),
        Text('Reading: ${studyTime.getHoursForSkill(SkillType.reading).toStringAsFixed(1)}h'),
        Text('Writing: ${studyTime.getHoursForSkill(SkillType.writing).toStringAsFixed(1)}h'),
        Text('Speaking: ${studyTime.getHoursForSkill(SkillType.speaking).toStringAsFixed(1)}h'),
      ],
    );
  },
)
```

### 4. Weekly Study Time Chart

```dart
BlocBuilder<StudyTimeBloc, StudyTimeState>(
  builder: (context, state) {
    final weeklyData = state.weeklyStudyTime?.weeklyMinutes ?? List.filled(7, 0);
    
    return WeeklyActivityChart(
      weeklyData: weeklyData, // [Mon, Tue, Wed, Thu, Fri, Sat, Sun]
    );
  },
)
```

## 📊 Data Structure

### StudyTimeModel
```dart
{
  userId: "user123",
  listeningMinutes: 120,
  readingMinutes: 90,
  writingMinutes: 60,
  speakingMinutes: 45,
  lastUpdated: DateTime
}
```

### WeeklyStudyTime
```dart
{
  userId: "user123",
  weeklyMinutes: [45, 60, 30, 75, 50, 90, 65], // Mon-Sun
  weekStartDate: DateTime
}
```

## 🔄 Auto-Reset Weekly Data

Weekly data tự động reset khi sang tuần mới. Logic được handle trong `study_time_storage.dart`:

```dart
if (!weeklyStudyTime.isCurrentWeek) {
  // New week started, clear old data
  await clearWeeklyStudyTime(userId);
  return null;
}
```

## 💾 Local Storage

Data được lưu trong SharedPreferences với key:
- `study_time_{userId}` - Total study time
- `weekly_study_time_{userId}` - Weekly study time

## 🎯 Skill Types

```dart
enum SkillType {
  listening,
  reading,
  writing,
  speaking,
}
```

## 📝 Events

- `loadStudyTime()` - Load data từ storage
- `addStudyTime(skill, minutes)` - Thêm thời gian học
- `clearStudyTime()` - Xóa tất cả data

## 🔍 State

```dart
StudyTimeState {
  isLoading: bool,
  studyTime: StudyTimeModel?,
  weeklyStudyTime: WeeklyStudyTime?,
  errorMessage: String?,
}
```

## 🎨 UI Integration

Đã được integrate vào:
- ✅ `progress_screen.dart` - Overall progress card
- ✅ `skill_progress_section.dart` - Skill-specific time
- ✅ `weekly_activity_chart.dart` - Weekly chart
- ✅ `study_streak_card.dart` - Weekly goal progress

## 🚨 Lưu Ý

1. **User ID**: Tất cả data được lưu theo userId, đảm bảo mỗi user có data riêng
2. **Auto-save**: StudyTimeTrackerService tự động save mỗi 5 phút
3. **Weekly Reset**: Data tuần tự động reset vào thứ 2 hàng tuần
4. **Dispose**: Nhớ gọi `endSession()` trong `dispose()` để save data
5. **Dependency Injection**: Đã được register trong injectable, sử dụng `getIt<StudyTimeBloc>()`

## 🔧 Testing

```dart
// Test add study time
context.read<StudyTimeBloc>().add(
  StudyTimeEvent.addStudyTime(
    skill: SkillType.listening,
    minutes: 30,
  ),
);

// Test clear data
context.read<StudyTimeBloc>().add(
  const StudyTimeEvent.clearStudyTime(),
);
```
