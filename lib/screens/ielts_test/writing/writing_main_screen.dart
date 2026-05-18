import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ielts_learning/helpers/enums/app_router.dart';
import 'package:ielts_learning/models/enums/ielts_test_type.dart';
import 'package:ielts_learning/models/ielts_exam_model.dart';
import 'package:ielts_learning/screens/common/widgets/search_bar_widget.dart';
import 'package:ielts_learning/screens/common/widgets/loading.dart';
import 'package:ielts_learning/screens/ielts_test/bloc/ielts_bloc.dart';
import 'package:ielts_learning/screens/ielts_test/common/widgets/custom_main_appbar.dart';
import 'package:ielts_learning/screens/ielts_test/common/widgets/quickcheck_test_widget.dart';
import 'package:ielts_learning/screens/ielts_test/common/widgets/test_list.dart';
import 'package:ielts_learning/screens/ielts_test/common/widgets/user_statistics_widget.dart';
import 'package:ielts_learning/screens/ielts_test/writing/writing_preview_screen.dart';
import 'package:ielts_learning/utils/func/searchData.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class WritingMainScreen extends StatefulWidget {
  const WritingMainScreen({super.key});

  @override
  State<WritingMainScreen> createState() => _WritingMainScreenState();
}

class _WritingMainScreenState extends State<WritingMainScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  late List<ExamIelts> filteredWritingTest;

  @override
  void initState() {
    super.initState();
    context.read<IeltsBloc>().add(
      IeltsEvent.getCurrentIeltsExamByType(IeltsTestType.writing),
    );
  }

  List<ExamIelts> _filterTests(List<ExamIelts> allWritingTests, String query) {
    return SearchData.search<ExamIelts>(
      items: allWritingTests,
      searchQuery: query,
      searchableFields: [(exam) => exam.title],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'IELTS Writing Exam',
        backgroundColor: AppColors.orangeLight.withOpacity(0.2),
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
                  icon: Icons.edit,
                  iconColor: AppColors.orangeLight,
                  iconBackgroundColor: AppColors.orangeLight,
                  buttonColor: AppColors.orangeLight,
                  onStart: () {
                    // Navigate to quick check test
                    print('Starting Writing Quick Check Test');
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

                TestsListWidget(
                  iconCard: Icons.edit,
                  ieltsExam: _filterTests(state.examIeltsCurrent, _searchQuery),
                  iconColor: AppColors.orangeLight,
                  iconBackgroundColor: AppColors.orangeLight,
                  progressColor: AppColors.gradientOrangeLight,
                  buttonColor: AppColors.orangeLight,
                  onTestTap: (test) {
                    context.pushNamed(
                      AppRouter.writingIeltsPreview.name,
                      extra: WritingPreviewData(examIelts: test),
                    );
                  },
                ),

                // User Statistics
                UserStatisticsWidget(
                  title: 'Writing Statistics',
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
