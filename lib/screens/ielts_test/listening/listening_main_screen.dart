import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ielts_learning/helpers/enums/app_router.dart';
import 'package:ielts_learning/models/enums/ielts_test_type.dart';
import 'package:ielts_learning/models/ielts_exam_model.dart';
import 'package:ielts_learning/screens/ielts_test/bloc/ielts_bloc.dart';
import 'package:ielts_learning/screens/ielts_test/common/widgets/user_statistics_widget.dart';
import 'package:ielts_learning/screens/ielts_test/common/widgets/custom_main_appbar.dart';
import 'package:ielts_learning/screens/ielts_test/common/widgets/test_list.dart';
import 'package:ielts_learning/screens/ielts_test/common/widgets/quickcheck_test_widget.dart';
import 'package:ielts_learning/screens/ielts_test/listening/listening_preview_screen.dart';
import 'package:ielts_learning/screens/common/widgets/loading.dart';
import 'package:ielts_learning/utils/func/searchData.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/screens/common/widgets/search_bar_widget.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class ListeningMainScreen extends StatefulWidget {
  const ListeningMainScreen({super.key});

  @override
  State<ListeningMainScreen> createState() => _ListeningMainScreenState();
}

class _ListeningMainScreenState extends State<ListeningMainScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  late List<ExamIelts> filteredListeningTest;

  @override
  void initState() {
    super.initState();
    context.read<IeltsBloc>().add(
      IeltsEvent.getCurrentIeltsExamByType(IeltsTestType.listening),
    );
  }

  List<ExamIelts> _filterTests(
    List<ExamIelts> allListeningTests,
    String query,
  ) {
    return SearchData.search<ExamIelts>(
      items: allListeningTests,
      searchQuery: query,
      searchableFields: [(exam) => exam.title],
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'IELTS Listening Exam',
        backgroundColor: AppColors.blueLight.withOpacity(0.2),
        foregroundColor: AppColors.black,
        titleColor: AppColors.black,
      ),
      body: BlocBuilder<IeltsBloc, IeltsState>(
        builder: (context, state) {
          // Show loading overlay when data is being fetched
          if (state.isLoading) {
            return const Loading();
          }

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Quick Check Test Widget
                QuickCheckTest(
                  title: 'Practice Test 6',
                  id: 'quick-check-test',
                  icon: Icons.headphones,
                  iconColor: AppColors.blueLight,
                  iconBackgroundColor: AppColors.blueLight,
                  buttonColor: AppColors.blueLight,
                  onStart: () {
                    // Navigate to quick check test
                    print('Starting Listening Quick Check Test');
                  },
                ),

                SizedBox(height: 24),

                // Search Bar
                CommonSearchBar(
                  controller: _searchController,
                  hintText: 'Search tests by title or description...',
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  onClear: () {
                    setState(() {
                      _searchQuery = '';
                    });
                  },
                ),

                SizedBox(height: 16),

                // Available Tests Header
                Text('Available Tests', style: AppStyle.subHeading),

                SizedBox(height: 12),

                // Tests List
                TestsListWidget(
                  iconCard: Icons.headphones,
                  ieltsExam: _filterTests(state.examIeltsCurrent, _searchQuery),
                  iconColor: AppColors.blueLight,
                  iconBackgroundColor: AppColors.blueLight,
                  progressColor: AppColors.gradientBlueLight,
                  buttonColor: AppColors.blueLight,
                  onTestTap: (test) {
                    context.pushNamed(
                      AppRouter.listeningIeltsPreview.name,
                      extra: ListeningPreviewData(examIelts: test),
                    );
                  },
                ),

                // User Statistics
                UserStatisticsWidget(
                  title: 'Listening Statistics',
                  testsCompleted: 8,
                  averageScore: 6.5,
                  studyTime: '45h',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
