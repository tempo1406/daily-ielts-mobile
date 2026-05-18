import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ielts_learning/core/base/api_response.dart';
import 'package:ielts_learning/core/interceptors/auth_interceptor.dart';
import 'package:ielts_learning/helpers/enums/app_router.dart';
import 'package:ielts_learning/screens/auth/bloc/login_bloc.dart';
import 'package:ielts_learning/screens/flash_card/flashcard_collections_screen.dart';
import 'package:ielts_learning/screens/home/bloc/streak/streak_bloc.dart';
import 'package:ielts_learning/screens/home/home_screen.dart';
import 'package:ielts_learning/screens/ielts_test/bloc/ielts_bloc.dart';
import 'package:ielts_learning/screens/main/widgets/custom_navbar.dart';
import 'package:ielts_learning/screens/practice/dashboard/practice_screen.dart';
import 'package:ielts_learning/screens/practice/listening_practice/bloc/listening_practive_bloc.dart';
import 'package:ielts_learning/screens/profile/profile_screen.dart';
import 'package:ielts_learning/screens/progress/progress_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 2;

  void changePage(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  final List<Widget> _pages = [
    const PracticeScreen(),
    const FlashcardCollectionsScreen(),
    const HomeScreen(),
    const ProgressScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<IeltsBloc, IeltsState>(
          listener: (context, state) {
            if (state.failure != null) {
              _handleError(state.failure!);
            }
          },
        ),
        BlocListener<StreakBloc, StreakState>(
          listener: (context, state) {
            if (state.failure != null) {
              _handleError(state.failure!);
            }
          },
        ),
        BlocListener<ListeningPracticeBloc, ListeningPracticeState>(
          listener: (context, state) {
            if (state.failure != null) {
              _handleError(state.failure!);
            }
          },
        ),
      ],
      child: Scaffold(
        extendBody: true,
        body: _pages[_currentIndex],
        bottomNavigationBar: CustomNavBar(
          currentIndex: _currentIndex,
          onTap: changePage,
        ),
      ),
    );
  }

  void _handleError(Failure<dynamic> failure) {
    print('Error: ${failure.message} (${failure.statusCode})');
    if (AuthInterceptor.forceLogoutStatusCodes.contains(failure.statusCode)) {
      print('Force logout due to error code: ${failure.statusCode}');
      context.read<LoginBloc>().add(const LoginEvent.logout());
      context.go(AppRouter.login.path);
      return;
    }
  }
}
