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
import 'package:ielts_learning/screens/ielts_test/reading/reading_preview_screen.dart';
import 'package:ielts_learning/screens/common/widgets/loading.dart';
import 'package:ielts_learning/utils/func/searchData.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/screens/common/widgets/search_bar_widget.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class ReadingMainScreen extends StatefulWidget {
  const ReadingMainScreen({super.key});

  @override
  State<ReadingMainScreen> createState() => _ReadingMainScreenState();
}

class _ReadingMainScreenState extends State<ReadingMainScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  late List<ExamIelts> filteredReadingTest;

  @override
  void initState() {
    super.initState();
    context.read<IeltsBloc>().add(
      IeltsEvent.getCurrentIeltsExamByType(IeltsTestType.reading),
    );
  }

  List<ExamIelts> _filterTests(List<ExamIelts> allReadingTests, String query) {
    return SearchData.search<ExamIelts>(
      items: allReadingTests,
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
        title: 'IELTS Reading Exam',
        backgroundColor: AppColors.redLight.withOpacity(0.2),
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
                QuickCheckTest(
                  title: 'Practice Test 6',
                  id: 'quick-check-test',
                  icon: Icons.menu_book,
                  iconColor: AppColors.redLight,
                  iconBackgroundColor: AppColors.redLight,
                  buttonColor: AppColors.redLight,
                  onStart: () {
                    print('Starting Reading Quick Check Test');
                  },
                ),
                SizedBox(height: 24),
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
                Text('Available Tests', style: AppStyle.subHeading),
                SizedBox(height: 12),
                TestsListWidget(
                  iconCard: Icons.menu_book,
                  ieltsExam: _filterTests(state.examIeltsCurrent, _searchQuery),
                  iconColor: AppColors.redLight,
                  iconBackgroundColor: AppColors.redLight,
                  progressColor: AppColors.gradientRedLight,
                  buttonColor: AppColors.redLight,
                  onTestTap: (test) {
                    context.pushNamed(
                      AppRouter.readingIeltsPreview.name,
                      extra: ReadingPreviewData(examIelts: test),
                    );
                  },
                ),
                UserStatisticsWidget(
                  title: 'Reading Statistics',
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
