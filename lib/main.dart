import 'package:firebase_core/firebase_core.dart';
import 'package:ielts_learning/core/firebase/firebase_options.dart';
import 'package:ielts_learning/core/di/injection.dart';
import 'package:ielts_learning/core/routes/app_router.dart';
import 'package:ielts_learning/data/repositories/auth_repository.dart';
import 'package:ielts_learning/data/repositories/ielts_repository.dart';
import 'package:ielts_learning/data/repositories/user_repository.dart';
import 'package:ielts_learning/data/repositories/vocabulary_repository.dart';
import 'package:ielts_learning/data/repositories/writing_practice_repository.dart';
import 'package:ielts_learning/data/repositories/practice_listening_repository.dart';
import 'package:ielts_learning/data/repositories/ranking_repository.dart';
import 'package:ielts_learning/data/repositories/setting_repository.dart';
import 'package:ielts_learning/data/repositories/streak_repository.dart';
import 'package:ielts_learning/data/sources/locals/streak_storage.dart';
import 'package:ielts_learning/data/sources/locals/study_time_storage.dart';
import 'package:ielts_learning/data/sources/locals/user_storage.dart';
import 'package:ielts_learning/screens/auth/bloc/login_bloc.dart';
import 'package:ielts_learning/screens/flash_card/bloc/flashcard_bloc.dart';
import 'package:ielts_learning/screens/home/bloc/streak/streak_bloc.dart';
import 'package:ielts_learning/screens/ielts_test/bloc/ielts_bloc.dart';
import 'package:ielts_learning/screens/practice/writing_practice/bloc/writing_practice_bloc.dart';
import 'package:ielts_learning/screens/practice/dashboard/bloc/ranking_bloc.dart';
import 'package:ielts_learning/screens/practice/listening_practice/bloc/listening_practive_bloc.dart';
import 'package:ielts_learning/core/services/notification/notification_manager.dart';
import 'package:ielts_learning/screens/profile/bloc/profile/profile_bloc.dart';
import 'package:ielts_learning/screens/progress/bloc/study_time_bloc.dart';
import 'package:ielts_learning/utils/gens/fonts.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:logger/logger.dart';

Future<void> _requestNotificationPermission() async {
  final status = await Permission.notification.status;
  if (!status.isGranted) {
    await Permission.notification.request();
  }
}

Future<void> _requestExactAlarmPermission() async {
  await Permission.scheduleExactAlarm.request();
}

void main() async {
  // Ensure the binding is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // initialize Google Mobile Ads
  await MobileAds.instance.initialize();

  // Configure dependencies (DI) - phải chạy trước khi dùng getIt
  await configureDependencies();

  // Xin quyền thông báo
  await _requestNotificationPermission();

  // (Tuỳ chọn) mở màn hình xin exact alarm
  await _requestExactAlarmPermission();

  // Initialize NotificationManager (quản lý cả Local & FCM notifications)
  final notificationManager = getIt<NotificationManager>();
  await notificationManager.initialize();

  // TEST: Thông báo test mỗi 5 giây (XÓA dòng này sau khi test xong)
  // await notificationManager.scheduleTestNotifications(
  //   intervalSeconds: 5,
  //   count: 10,
  // );
  runApp(
    MultiBlocProvider(
      providers: [
        // Add your blocs here
        BlocProvider(
          create: (_) => LoginBloc(getIt<AuthRepository>(), getIt<Logger>()),
        ),

        BlocProvider(
          create: (_) => IeltsBloc(getIt<IeltsRepository>(), getIt<Logger>()),
        ),

        BlocProvider(
          create:
              (_) => WritingPracticeBloc(
                getIt<WritingPracticeRepository>(),
                getIt<Logger>(),
              ),
        ),

        BlocProvider(
          create:
              (_) => ListeningPracticeBloc(
                getIt<PracticeListeningRepository>(),
                getIt<SettingRepository>(),
                getIt<Logger>(),
              ),
        ),

        BlocProvider(
          create:
              (context) => StreakBloc(
                getIt<StreakRepository>(),
                getIt<StreakStorage>(),
                getIt<Logger>(),
              )..add(const StreakEvent.getStreak()),
        ),
        BlocProvider(
          create:
              (_) => RankingBloc(getIt<RankingRepository>(), getIt<Logger>()),
        ),
        BlocProvider(
          create:
              (context) =>
                  ProfileBloc(getIt<UserRepository>(), getIt<Logger>())
                    ..add(const ProfileEvent.startWatching()),
        ),
        BlocProvider(
          create:
              (_) =>
                  FlashcardBloc(getIt<VocabularyRepository>(), getIt<Logger>())
                    ..add(const FlashcardEvent.loadVocabularies()),
        ),
        BlocProvider(
          create:
              (_) => StudyTimeBloc(
                getIt<StudyTimeStorage>(),
                getIt<UserStorage>(),
                getIt<Logger>(),
              )..add(const StudyTimeEvent.loadStudyTime()),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Add AppLifecycleListener here
  late AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    // Listen to app lifecycle
    // onResume: Callback khi app được mở lại
    // onStateChange: Callback cho mọi thay đổi state
    _lifecycleListener = AppLifecycleListener(
      onResume: _onAppResume,
      onStateChange: _onStateChange,
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  void _onAppResume() {
    // Callback khi app được mở lại
    if (mounted) {
      // Reload streak data để check xem có qua ngày mới không
      context.read<StreakBloc>().add(const StreakEvent.getStreak());
    }
  }

  void _onStateChange(AppLifecycleState state) {
    // Callback cho mọi thay đổi state
    switch (state) {
      case AppLifecycleState.resumed:
        _onAppResume();
        break;
      case AppLifecycleState.paused:
        break;
      case AppLifecycleState.detached:
        break;
      case AppLifecycleState.inactive:
        break;
      case AppLifecycleState.hidden:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: FontFamily.beVN,
      ),
      routerConfig: goRouter,
    );
  }
}
