import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:ielts_learning/core/di/injection.dart';
import 'package:ielts_learning/data/sources/locals/auth_storage.dart';
import 'package:ielts_learning/data/sources/locals/onboarding_storage.dart';
import 'package:ielts_learning/helpers/enums/app_router.dart';
import 'package:ielts_learning/screens/auth/login_screen.dart';
import 'package:ielts_learning/screens/auth/register_screen.dart';
import 'package:ielts_learning/screens/ielts_test/listening/listening_passage_screen.dart';
import 'package:ielts_learning/screens/ielts_test/listening/listening_preview_screen.dart';
import 'package:ielts_learning/screens/ielts_test/listening/listening_result_screen.dart';
import 'package:ielts_learning/screens/ielts_test/reading/reading_passage_screen.dart';
import 'package:ielts_learning/screens/ielts_test/reading/reading_preview_screen.dart';
import 'package:ielts_learning/screens/ielts_test/reading/reading_result_screen.dart';
import 'package:ielts_learning/screens/ielts_test/writing/writing_main_screen.dart';
import 'package:ielts_learning/screens/ielts_test/writing/writing_passage_screen.dart';
import 'package:ielts_learning/screens/ielts_test/writing/writing_preview_screen.dart';
import 'package:ielts_learning/screens/ielts_test/writing/writing_result_screen.dart';
import 'package:ielts_learning/screens/main/widgets/custom_navbar.dart';
import 'package:ielts_learning/screens/onboarding/onboarding_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:ielts_learning/screens/ielts_test/listening/listening_main_screen.dart';
import 'package:ielts_learning/screens/ielts_test/reading/reading_main_screen.dart';
import 'package:ielts_learning/screens/main/main_screen.dart';
import 'package:ielts_learning/screens/practice/dashboard/practice_screen.dart';
import 'package:ielts_learning/screens/practice/listening_practice/categories_list_screen.dart';
import 'package:ielts_learning/screens/practice/listening_practice/questions_list_screen.dart';
import 'package:ielts_learning/screens/practice/listening_practice/sessions_list_screen.dart';
import 'package:ielts_learning/screens/practice/writing_practice/screens/ielts_selection_screen.dart';
import 'package:ielts_learning/screens/practice/writing_practice/screens/paragraph_writing_screen.dart';
import 'package:ielts_learning/screens/practice/writing_practice/screens/sentence_writing_screen.dart';
import 'package:ielts_learning/screens/practice/writing_practice/screens/writing_overview_screen.dart';
import 'package:ielts_learning/screens/practice/writing_practice/writing_practice_screen.dart';
import 'package:ielts_learning/screens/flash_card/flashcard_collections_screen.dart';
import 'package:ielts_learning/screens/flash_card/flashcard_detail_screen.dart';
import 'package:ielts_learning/screens/profile/profile_screen.dart';
import 'package:ielts_learning/screens/splash/splash_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter goRouter = GoRouter(
  initialLocation: AppRouter.splash.path,
  navigatorKey: _rootNavigatorKey,
  redirect: (context, state) {
    final splashStorage = getIt<OnboardingStorage>();
    final hasSeenSplash = splashStorage.hasSeenOnboarding();
    // If user hasn't seen splash, redirect to splash
    if (!hasSeenSplash) {
      return AppRouter.onboarding.path;
    }

    final authStorage = getIt<AuthStorage>();
    final isLoggedIn = authStorage.getAccessToken() != null;
    final loggingIn = state.uri.path == AppRouter.login.path;
    final registering = state.uri.path == AppRouter.register.path;

    if (!isLoggedIn && !(loggingIn || registering)) {
      return AppRouter.login.path;
    }

    if (isLoggedIn && (loggingIn || registering)) {
      return AppRouter.main.path;
    }

    return null;
  },
  routes: [
    ShellRoute(
      builder: (context, state, child) {
        return Scaffold(
          body: child,
          bottomNavigationBar: CustomNavBar(
            currentIndex: state.uri.path == AppRouter.profile.path ? 4 : 2,
            onTap: (index) {
              context.go(AppRouter.main.path);
            },
          ),
        );
      },
      routes: [
        GoRoute(
          path: AppRouter.profile.path,
          pageBuilder:
              (context, state) =>
                  CupertinoPage(child: ProfileScreen(), key: state.pageKey),
        ),
      ],
    ),
    GoRoute(
      path: AppRouter.splash.path,
      pageBuilder:
          (context, state) =>
              NoTransitionPage(child: SplashScreen(), key: state.pageKey),
    ),
    GoRoute(
      path: AppRouter.onboarding.path,
      pageBuilder:
          (context, state) =>
              NoTransitionPage(child: OnboardingScreen(), key: state.pageKey),
    ),
    GoRoute(
      path: AppRouter.login.path,
      pageBuilder:
          (context, state) =>
              NoTransitionPage(child: LoginScreen(), key: state.pageKey),
    ),
    GoRoute(
      path: AppRouter.register.path,
      pageBuilder:
          (context, state) =>
              NoTransitionPage(child: RegisterScreen(), key: state.pageKey),
    ),
    GoRoute(
      path: AppRouter.main.path,
      pageBuilder:
          (context, state) =>
              NoTransitionPage(child: MainScreen(), key: state.pageKey),
    ),
    GoRoute(
      path: AppRouter.practice.path,
      pageBuilder:
          (context, state) =>
              CupertinoPage(child: PracticeScreen(), key: state.pageKey),
    ),
    GoRoute(
      path: AppRouter.listeningPracticeCategories.path,
      pageBuilder: (context, state) {
        return CupertinoPage(child: CategoriesListScreen(), key: state.pageKey);
      },
    ),
    GoRoute(
      path: AppRouter.listeningPracticeSessions.path,
      name: AppRouter.listeningPracticeSessions.name,
      pageBuilder: (context, state) {
        final id = state.pathParameters['categoryId']!;
        return CupertinoPage(
          child: SessionsListScreen(
            sessionsListData: SessionsListData(categoryId: int.parse(id)),
          ),
          key: state.pageKey,
        );
      },
    ),
    GoRoute(
      path: AppRouter.listeningPracticeQuestions.path,
      name: AppRouter.listeningPracticeQuestions.name,
      pageBuilder: (context, state) {
        final lessonId = state.pathParameters['lessonId']!;
        final lessonTitle = state.extra as String?;
        return CupertinoPage(
          child: QuestionsListScreen(
            lessonId: int.parse(lessonId),
            lessonTitle: lessonTitle,
          ),
          key: state.pageKey,
        );
      },
    ),
    GoRoute(
      path: AppRouter.writingPracticeOverview.path,
      pageBuilder: (context, state) {
        return CupertinoPage(
          child: const WritingOverviewScreen(),
          key: state.pageKey,
        );
      },
    ),
    GoRoute(
      path: AppRouter.writingPracticeParagraph.path,
      pageBuilder: (context, state) {
        return CupertinoPage(
          child: const ParagraphWritingScreen(),
          key: state.pageKey,
        );
      },
    ),
    GoRoute(
      path: AppRouter.writingPracticeSentence.path,
      pageBuilder: (context, state) {
        return CupertinoPage(
          child: const SentenceWritingScreen(),
          key: state.pageKey,
        );
      },
    ),
    GoRoute(
      path: AppRouter.writingPracticeIelts.path,
      pageBuilder: (context, state) {
        return CupertinoPage(
          child: const IELTSSelectionScreen(),
          key: state.pageKey,
        );
      },
    ),
    GoRoute(
      path: AppRouter.writingPractice.path,
      pageBuilder: (context, state) {
        final practiceId = state.pathParameters['practiceId']!;
        return CupertinoPage(
          child: WritingPracticeScreen(practiceId: practiceId),
          key: state.pageKey,
        );
      },
    ),
    GoRoute(
      path: AppRouter.listeningIelts.path,
      pageBuilder:
          (context, state) =>
              CupertinoPage(child: ListeningMainScreen(), key: state.pageKey),
    ),
    GoRoute(
      path: AppRouter.listeningIeltsPreview.path,
      name: AppRouter.listeningIeltsPreview.name,
      pageBuilder: (context, state) {
        final extraData = state.extra as ListeningPreviewData?;
        return CupertinoPage(
          child: ListeningPreviewScreen(listeningPreviewData: extraData!),
          key: state.pageKey,
        );
      },
    ),
    GoRoute(
      path: AppRouter.listeningIeltsPassage.path,
      name: AppRouter.listeningIeltsPassage.name,
      pageBuilder: (context, state) {
        final id = state.pathParameters['testId']!;
        return CupertinoPage(
          child: ListeningPassageScreen(
            passageData: ListeningPassageData(testId: id),
          ),
          key: state.pageKey,
        );
      },
    ),
    GoRoute(
      path: AppRouter.listeningIeltsResult.path,
      name: AppRouter.listeningIeltsResult.name,
      pageBuilder: (context, state) {
        final extra = state.extra as ListeningResultData;
        return CupertinoPage(
          child: ListeningResultScreen(data: extra),
          key: state.pageKey,
        );
      },
    ),
    GoRoute(
      path: AppRouter.readingIelts.path,
      pageBuilder:
          (context, state) =>
              CupertinoPage(child: ReadingMainScreen(), key: state.pageKey),
    ),
    GoRoute(
      path: AppRouter.readingIeltsPreview.path,
      name: AppRouter.readingIeltsPreview.name,
      pageBuilder: (context, state) {
        final extraData = state.extra as ReadingPreviewData?;
        return CupertinoPage(
          child: ReadingPreviewScreen(readingPreviewData: extraData!),
          key: state.pageKey,
        );
      },
    ),
    GoRoute(
      path: AppRouter.readingIeltsPassage.path,
      name: AppRouter.readingIeltsPassage.name,
      pageBuilder: (context, state) {
        final id = state.pathParameters['testId']!;
        return CupertinoPage(
          child: ReadingPassageScreen(
            passageData: ReadingPassageData(testId: id),
          ),
          key: state.pageKey,
        );
      },
    ),
    GoRoute(
      path: AppRouter.readingIeltsResult.path,
      name: AppRouter.readingIeltsResult.name,
      pageBuilder: (context, state) {
        final extra = state.extra as ReadingResultData;
        return CupertinoPage(
          child: ReadingResultScreen(data: extra),
          key: state.pageKey,
        );
      },
    ),
    GoRoute(
      path: AppRouter.writingIelts.path,
      pageBuilder:
          (context, state) =>
              CupertinoPage(child: WritingMainScreen(), key: state.pageKey),
    ),
    GoRoute(
      path: AppRouter.writingIeltsPreview.path,
      name: AppRouter.writingIeltsPreview.name,
      pageBuilder: (context, state) {
        final extraData = state.extra as WritingPreviewData?;
        return CupertinoPage(
          child: WritingPreviewScreen(writingPreviewData: extraData!),
          key: state.pageKey,
        );
      },
    ),
    GoRoute(
      path: AppRouter.writingIeltsPassage.path,
      name: AppRouter.writingIeltsPassage.name,
      pageBuilder: (context, state) {
        final id = state.pathParameters['testId']!;
        return CupertinoPage(
          child: WritingPassageScreen(
            passageData: WritingPassageData(testId: id),
          ),
          key: state.pageKey,
        );
      },
    ),
    GoRoute(
      path: AppRouter.writingIeltsResult.path,
      name: AppRouter.writingIeltsResult.name,
      pageBuilder: (context, state) {
        final extra = state.extra as WritingResultData;
        return CupertinoPage(
          child: WritingResultScreen(resultData: extra),
          key: state.pageKey,
        );
      },
    ),
    GoRoute(
      path: AppRouter.flashcardCollections.path,
      pageBuilder: (context, state) {
        return CupertinoPage(
          child: const FlashcardCollectionsScreen(),
          key: state.pageKey,
        );
      },
    ),
    GoRoute(
      path: AppRouter.flashcardDetail.path,
      name: AppRouter.flashcardDetail.name,
      pageBuilder: (context, state) {
        final collectionId = state.pathParameters['collectionId']!;
        return CupertinoPage(
          child: FlashcardDetailScreen(collectionId: collectionId),
          key: state.pageKey,
        );
      },
    ),
  ],
);
