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
import 'available_exercises_screen.dart';

class ParagraphWritingScreen extends StatefulWidget {
  const ParagraphWritingScreen({super.key});

  @override
  State<ParagraphWritingScreen> createState() => _ParagraphWritingScreenState();
}

class _ParagraphWritingScreenState extends State<ParagraphWritingScreen> {
  WritingLevel? _selectedLevel;
  WritingCategory? _selectedCategory;
  bool _hasInitialized = false; // Flag to prevent re-fetching on rebuild

  bool get _canStartPractice =>
      _selectedLevel != null && _selectedCategory != null;

  @override
  void initState() {
    super.initState();
    // Don't auto-select level - let user choose
    // Fetch all categories for beginner level by default (but don't select it)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final currentState = context.read<WritingPracticeBloc>().state;

      // Check if we need to fetch paragraph categories
      // Fetch if: categories are empty OR categories are NOT for paragraph type
      final needsFetch =
          currentState.categories.isEmpty ||
          currentState.categories.any((cat) => cat.type != 'paragraph');

      if (needsFetch && !_hasInitialized) {
        _hasInitialized = true;

        // Fetch categories for beginner level to show options
        context.read<WritingPracticeBloc>().add(
          const WritingPracticeEvent.getCategories(
            type: 'paragraph',
            level: 'beginner',
          ),
        );
      }
    });
  }

  void _fetchCategories() {
    if (_selectedLevel == null) return;

    // Fetch categories from API based on selected level
    context.read<WritingPracticeBloc>().add(
      WritingPracticeEvent.getCategories(
        type: 'paragraph',
        level: _selectedLevel!.apiValue,
      ),
    );
  }

  void _startPractice() {
    if (!_canStartPractice) return;

    print(
      '🚀 Starting practice with category: ${_selectedCategory!.category}, id: ${_selectedCategory!.id}',
    );

    // Map WritingCategory to ContentType for navigation
    final contentType = _mapToContentType(_selectedCategory!.category);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => AvailableExercisesScreen(
              level: _selectedLevel!,
              contentType: contentType,
            ),
      ),
    ).then((_) {
      if (!mounted) return;

      // When coming back, re-fetch all categories to restore full list
      final currentState = context.read<WritingPracticeBloc>().state;

      // If categories were replaced (count is 1), re-fetch all categories
      if (currentState.categories.length == 1 && _selectedLevel != null) {

        context.read<WritingPracticeBloc>().add(
          WritingPracticeEvent.getCategories(
            type: 'paragraph',
            level: _selectedLevel!.apiValue,
          ),
        );
      }
    });
  }

  // Helper method to map API category string to ContentType enum
  ContentType _mapToContentType(String category) {
    switch (category) {
      case 'email':
        return ContentType.emails;
      case 'diary':
        return ContentType.diaries;
      case 'essay':
        return ContentType.essays;
      case 'article':
        return ContentType.articles;
      case 'story':
        return ContentType.stories;
      case 'report':
        return ContentType.reports;
      default:
        return ContentType.essays; // Default fallback
    }
  }

  // Helper method to get icon for category
  String _getCategoryIcon(String category) {
    switch (category) {
      case 'email':
        return '✉️';
      case 'diary':
        return '📘';
      case 'essay':
        return '✏️';
      case 'article':
        return '📰';
      case 'story':
        return '📖';
      case 'report':
        return '📊';
      default:
        return '📝';
    }
  }

  // Helper method to format category title
  String _formatCategoryTitle(String category) {
    return category[0].toUpperCase() + category.substring(1);
  }

  // Helper method to get category description
  String _getCategoryDescription(String category) {
    switch (category) {
      case 'email':
        return 'Business and personal correspondence';
      case 'diary':
        return 'Personal reflections and experiences';
      case 'essay':
        return 'Academic and opinion pieces';
      case 'article':
        return 'News and magazine content';
      case 'story':
        return 'Short stories and narratives';
      case 'report':
        return 'Business and research reports';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'Paragraph Writing',
        backgroundColor: AppColors.orange.withValues(alpha: 0.1),
        foregroundColor: AppColors.black,
        titleColor: AppColors.black,
        centerTitle: true,
      ),
      body: BlocConsumer<WritingPracticeBloc, WritingPracticeState>(
        listener: (context, state) {
          // Show error if any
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
                            color: AppColors.blue,
                          ),
                          const SizedBox(height: 16),
                          ...WritingLevel.values.map((level) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: PracticeLevelCard(
                                icon: level.icon,
                                title: level.displayName,
                                description: level.description,
                                duration: level.duration,
                                isSelected: _selectedLevel == level,
                                onTap: () {
                                  setState(() {
                                    _selectedLevel = level;
                                    _selectedCategory =
                                        null; // Reset category when level changes
                                  });
                                  _fetchCategories(); // Fetch categories for new level
                                },
                                accentColor: AppColors.blue,
                              ),
                            );
                          }),
                          const SizedBox(height: 32),

                          // Content Type Selection Section
                          PracticeSectionHeader(
                            icon: Icons.category_rounded,
                            title: 'Select Content Type',
                            subtitle: 'Choose what you want to practice',
                            color: AppColors.orange,
                          ),
                          const SizedBox(height: 16),
                          // Show categories from API
                          if (state.categories.isNotEmpty)
                            GridView.count(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              crossAxisCount: 2,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 1.0,
                              children:
                                  state.categories.map((category) {
                                    return PracticeCategoryCard(
                                      icon: _getCategoryIcon(category.category),
                                      title: _formatCategoryTitle(
                                        category.category,
                                      ),
                                      description: _getCategoryDescription(
                                        category.category,
                                      ),
                                      isSelected: _selectedCategory == category,
                                      onTap: () {
                                        setState(() {
                                          _selectedCategory = category;
                                        });
                                      },
                                      accentColor: AppColors.orange,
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
                        ],
                      ),
                    ),
                    // Loading overlay
                    if (state.isLoading)
                      Container(
                        color: Colors.black.withValues(alpha: 0.3),
                        child: const Center(child: Loading()),
                      ),
                  ],
                ),
              ),

              // Start Practice Button - Fixed at bottom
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
