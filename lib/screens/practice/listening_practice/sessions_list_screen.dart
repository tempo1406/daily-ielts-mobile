import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ielts_learning/helpers/enums/app_router.dart';
import 'package:ielts_learning/models/listening_practice_model.dart';
import 'package:ielts_learning/screens/common/widgets/custom_tabar.dart';
import 'package:ielts_learning/screens/common/widgets/loading.dart';
import 'package:ielts_learning/screens/practice/listening_practice/bloc/listening_practive_bloc.dart';
import 'package:ielts_learning/screens/practice/listening_practice/listen_and_read_screen.dart';
import 'package:ielts_learning/screens/practice/listening_practice/video_listen_and_read_screen.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/bottom_action_bar.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/custom_appbar.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/filter_dialog.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/session_card.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/session_statistics_card.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class SessionsListData {
  final int categoryId;
  SessionsListData({required this.categoryId});
}

class SessionsListScreen extends StatefulWidget {
  final SessionsListData sessionsListData;

  const SessionsListScreen({super.key, required this.sessionsListData});

  @override
  State<SessionsListScreen> createState() => _SessionsListScreenState();
}

class _SessionsListScreenState extends State<SessionsListScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final Map<int, bool> _expandedSections = {};

  // For Listen & Read tab
  final Set<int> _selectedLessons = {};
  bool _isShuffled = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    context.read<ListeningPracticeBloc>().add(
      ListeningPracticeEvent.getSessions(widget.sessionsListData.categoryId),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged(int index) {
    setState(() {
      _tabController.index = index;
    });
  }

  void _showFilterDialog() {
    FilterDialog.show(context);
  }

  void _toggleSection(int sectionId) {
    setState(() {
      _expandedSections[sectionId] = !(_expandedSections[sectionId] ?? false);
    });
  }

  void _navigateToLesson(LessonListeningPractice lesson) {
    context.pushNamed(
      AppRouter.listeningPracticeQuestions.name,
      pathParameters: {'lessonId': lesson.id.toString()},
      extra: lesson.title,
    );
  }

  void _navigateToListenAndReadLesson(LessonListeningPractice lesson) {
    if (lesson.lessonDetailListening.isVideo) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => VideoListenAndReadScreen(lesson: lesson),
        ),
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ListenAndReadScreen(lesson: lesson),
        ),
      );
    }
  }

  void _toggleLessonSelection(int lessonId) {
    setState(() {
      if (_selectedLessons.contains(lessonId)) {
        _selectedLessons.remove(lessonId);
      } else {
        _selectedLessons.add(lessonId);
      }
    });
  }

  void _toggleShuffle() {
    setState(() {
      _isShuffled = !_isShuffled;
    });
  }

  void _startSelectedLessons(List<SessionListeningPractice> sessions) {
    if (_selectedLessons.isEmpty) return;

    // Get selected lessons
    List<LessonListeningPractice> selectedLessons = [];
    for (final session in sessions) {
      for (final lesson in session.lessonsListening) {
        if (_selectedLessons.contains(lesson.id)) {
          selectedLessons.add(lesson);
        }
      }
    }

    if (_isShuffled) {
      selectedLessons.shuffle();
    }

    // Navigate to first lesson based on current tab
    if (selectedLessons.isNotEmpty) {
      if (_tabController.index == 0) {
        _navigateToLesson(selectedLessons.first);
      } else {
        if (selectedLessons.first.lessonDetailListening.isVideo) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => VideoListenAndReadScreen(
                lesson: selectedLessons.first,
                playlist: selectedLessons,
                initialIndex: 0,
              ),
            ),
          );
        } else {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => ListenAndReadScreen(
                lesson: selectedLessons.first,
                playlist: selectedLessons,
                initialIndex: 0,
              ),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundSecondary,
      appBar: CustomAppBar(
        title: 'Sessions List',
        backButtonText: 'Practice',
        onFilterTap: _showFilterDialog,
        showFilterButton: true,
        customActions: [
          IconButton(
            onPressed: _showFilterDialog,
            icon: const Icon(Icons.filter_list),
          ),
        ],
        backgroundColor: AppColors.blueLight.withOpacity(0.2),
        foregroundColor: AppColors.black,
        titleColor: AppColors.black,
      ),
      body: BlocBuilder<ListeningPracticeBloc, ListeningPracticeState>(
        builder: (context, state) {
          return Stack(
            children: [
              Column(
                children: [
                  CustomTabBar(
                    tabController: _tabController,
                    onTabChanged: _onTabChanged,
                    tabLabels: const ['Listen and Type', 'Listen and Read'],
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                  Expanded(
                    child: AnimatedBuilder(
                      animation: _tabController,
                      builder: (context, child) {
                        return _tabController.index == 0
                            ? _buildSessionsList(state.sessions)
                            : _buildListenAndReadTab(state.sessions);
                      },
                    ),
                  ),
                ],
              ),
              if (state.isLoadingSessions) const Loading(withBackground: true),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSessionsList(List<SessionListeningPractice> sessions) {
    if (sessions.isEmpty) {
      return const Center(child: Text('No sessions available'));
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: sessions.length + 1,
      itemBuilder: (context, index) {
        // First item is the statistics card
        if (index == 0) {
          return SessionStatisticsCard(sessions: sessions);
        }

        final session = sessions[index - 1];
        final isExpanded = _expandedSections[session.id] ?? false;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SessionCard(
            session: session,
            isExpanded: isExpanded,
            onTap: () => _toggleSection(session.id),
            onLessonTap: _navigateToLesson,
          ),
        );
      },
    );
  }

  Widget _buildListenAndReadTab(List<SessionListeningPractice> sessions) {
    return Column(
      children: [
        Expanded(
          child:
              sessions.isEmpty
                  ? const Center(child: Text('No sessions available'))
                  : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 16, top: 8),
                    itemCount: sessions.length,
                    itemBuilder: (context, index) {
                      final session = sessions[index];
                      final isExpanded = _expandedSections[session.id] ?? false;

                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: SessionCard(
                          session: session,
                          isExpanded: isExpanded,
                          onTap: () => _toggleSection(session.id),
                          onLessonTap: _navigateToListenAndReadLesson,
                          showSelection: true,
                          selectedLessons: _selectedLessons,
                          onLessonSelectionChanged: _toggleLessonSelection,
                          showProgress: false,
                          hideQuestionCount: true,
                        ),
                      );
                    },
                  ),
        ),
        BottomActionBar(
          data: BottomActionBarData(
            selectedLessonsCount: _selectedLessons.length,
            isShuffled: _isShuffled,
            onToggleShuffle: _toggleShuffle,
            onStartSelectedLessons: () => _startSelectedLessons(sessions),
          ),
        ),
      ],
    );
  }
}
