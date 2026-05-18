import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ielts_learning/screens/common/widgets/loading.dart';
import 'package:ielts_learning/screens/ielts_test/common/widgets/custom_main_appbar.dart';
import 'package:ielts_learning/screens/practice/common/widgets/practice_category_card.dart';
import 'package:ielts_learning/screens/practice/common/widgets/practice_level_card.dart';
import 'package:ielts_learning/screens/practice/common/widgets/practice_section_header.dart';
import 'package:ielts_learning/screens/practice/common/widgets/practice_start_button.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import '../../../../helpers/enums/writing_practice_enum.dart';
import '../../../../models/writing_practice_model.dart';
import '../bloc/writing_practice_bloc.dart';
import 'sentence_exercise_screen.dart';

class SentenceWritingScreen extends StatefulWidget {
  const SentenceWritingScreen({super.key});

  @override
  State<SentenceWritingScreen> createState() => _SentenceWritingScreenState();
}

class _SentenceWritingScreenState extends State<SentenceWritingScreen> {
  WritingLevel? _selectedLevel;
  WritingCategory? _selectedCategory;
  bool _hasNavigated = false;
  bool _hasInitialized = false;

  bool get _canStartPractice =>
      _selectedLevel != null && _selectedCategory != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final currentState = context.read<WritingPracticeBloc>().state;

      // Check if we need to fetch sentence categories
      // Fetch if: categories are empty OR categories are NOT for sentence type
      final needsFetch =
          currentState.categories.isEmpty ||
          currentState.categories.any((cat) => cat.type != 'sentence');

      if (needsFetch && !_hasInitialized) {
        _hasInitialized = true;
        context.read<WritingPracticeBloc>().add(
          const WritingPracticeEvent.getCategories(
            type: 'sentence',
            level: 'beginner',
          ),
        );
      }
    });
  }

  void _fetchCategories() {
    if (_selectedLevel == null) return;

    context.read<WritingPracticeBloc>().add(
      WritingPracticeEvent.getCategories(
        type: 'sentence',
        level: _selectedLevel!.apiValue,
      ),
    );
  }

  void _fetchExercises() {
    if (_selectedCategory == null) return;

    context.read<WritingPracticeBloc>().add(
      WritingPracticeEvent.getExercises(
        categoryId: _selectedCategory!.id,
        forceRefresh: true,
      ),
    );
  }

  void _startPractice() {
    if (!_canStartPractice) return;
    _hasNavigated = false;
    _fetchExercises();
  }

  SentenceCategory _mapToSentenceCategory(String category) {
    switch (category) {
      case 'personal-communication':
        return SentenceCategory.personalCommunication;
      case 'everyday-life':
        return SentenceCategory.everydayLife;
      case 'transportation-travel':
        return SentenceCategory.transportationTravel;
      case 'school-education':
        return SentenceCategory.schoolEducation;
      case 'work-business':
        return SentenceCategory.workBusiness;
      case 'public-services':
        return SentenceCategory.publicServices;
      case 'health-medicine':
        return SentenceCategory.healthMedicine;
      case 'shopping-money':
        return SentenceCategory.shoppingMoney;
      default:
        return SentenceCategory.everydayLife;
    }
  }

  String _getCategoryIcon(String category) {
    switch (category) {
      case 'personal-communication':
        return '👤';
      case 'everyday-life':
        return '🏠';
      case 'transportation-travel':
        return '🚌';
      case 'school-education':
        return '🎓';
      case 'work-business':
        return '💼';
      case 'public-services':
        return '🏢';
      case 'health-medicine':
        return '💊';
      case 'shopping-money':
        return '🛒';
      default:
        return '📝';
    }
  }

  String _formatCategoryTitle(String category) {
    return category
        .split('-')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' & ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFCFC),
      appBar: CustomAppBar(
        title: 'Sentence Writing',
        backgroundColor: const Color(0xFFF9B208).withValues(alpha: 0.1),
        foregroundColor: AppColors.black,
        titleColor: AppColors.black,
        centerTitle: true,
      ),
      body: BlocConsumer<WritingPracticeBloc, WritingPracticeState>(
        listener: (context, state) {
          if (state.exercises.isNotEmpty &&
              !state.isLoading &&
              !_hasNavigated) {
            _hasNavigated = true;

            final firstIncompleteExercise = state.exercises.firstWhere(
              (exercise) => exercise.status != 'completed',
              orElse: () => state.exercises.first,
            );

            final categoryName = _selectedCategory!.category;
            final sentenceCategory = _mapToSentenceCategory(categoryName);

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SentenceExerciseScreen(
                  exerciseId: firstIncompleteExercise.id,
                  level: _selectedLevel!,
                  category: sentenceCategory,
                  exercises: state.exercises,
                ),
              ),
            ).then((_) {
              _hasNavigated = false;
            });
          }

          if (state.failure != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.failure?.message ?? 'Error occurred'),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          return Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Level Selection Section
                          PracticeSectionHeader(
                            icon: Icons.trending_up_rounded,
                            title: 'Choose Your Level',
                            subtitle:
                                'Select the difficulty that matches your skills',
                            color: const Color(0xFFF9B208),
                          ),
                          const SizedBox(height: 16),
                          ...WritingLevel.values.map((level) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: PracticeLevelCard(
                                icon: level.icon,
                                title: level.displayName,
                                description: level.sentenceDescription,
                                isSelected: _selectedLevel == level,
                                onTap: () {
                                  setState(() {
                                    _selectedLevel = level;
                                    _selectedCategory =
                                        null; // Reset category when level changes
                                  });
                                  _fetchCategories(); // Fetch categories for new level
                                },
                                accentColor: const Color(0xFFF9B208),
                              ),
                            );
                          }),
                          const SizedBox(height: 32),

                          PracticeSectionHeader(
                            icon: Icons.category_rounded,
                            title: 'Select Category',
                            subtitle: 'Choose a topic to practice',
                            color: AppColors.green,
                          ),
                          const SizedBox(height: 16),
                          if (state.categories.isNotEmpty)
                            GridView.count(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              crossAxisCount: 2,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 1.1,
                              children:
                                  state.categories.map((category) {
                                    return PracticeCategoryCard(
                                      icon: _getCategoryIcon(category.category),
                                      title: _formatCategoryTitle(
                                        category.category,
                                      ),
                                      isSelected: _selectedCategory == category,
                                      onTap: () {
                                        setState(() {
                                          _selectedCategory = category;
                                        });
                                      },
                                      accentColor: AppColors.green,
                                    );
                                  }).toList(),
                            )
                          else if (state.categories.isEmpty && !state.isLoading)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(20),
                                child: Text(
                                  'No categories available for this level',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                    if (state.isLoading)
                      Container(
                        color: Colors.black.withValues(alpha: 0.3),
                        child: const Center(child: Loading()),
                      ),
                  ],
                ),
              ),

              PracticeStartButtonRocket(
                isEnabled: _canStartPractice && !state.isLoading,
                onPressed: _startPractice,
                text: state.isLoading ? 'Loading...' : 'Start Practice',
                backgroundColor: const Color(0xFFF9B208),
              ),
            ],
          );
        },
      ),
    );
  }
}
