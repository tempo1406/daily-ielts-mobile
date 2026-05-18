import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ielts_learning/screens/common/widgets/loading.dart';
import 'package:ielts_learning/screens/ielts_test/common/widgets/custom_main_appbar.dart';
import 'package:ielts_learning/screens/practice/common/widgets/filters_section_widget.dart';
import 'package:ielts_learning/screens/practice/common/widgets/pagination_section_widget.dart';
import 'package:ielts_learning/screens/practice/writing_practice/bloc/writing_practice_bloc.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import '../../../../helpers/enums/writing_practice_enum.dart';
import '../../../../models/writing_practice_model.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/exercise_card_widget.dart';
import 'exercise_detail_screen.dart';

class AvailableExercisesScreen extends StatefulWidget {
  final WritingLevel level;
  final ContentType contentType;

  const AvailableExercisesScreen({
    super.key,
    required this.level,
    required this.contentType,
  });

  @override
  State<AvailableExercisesScreen> createState() =>
      _AvailableExercisesScreenState();
}

class _AvailableExercisesScreenState extends State<AvailableExercisesScreen> {
  String _selectedTopic = ''; // Store as string (additionalInfo from API)
  ExerciseStatus? _selectedStatus;
  int _currentPage = 1;
  final int _itemsPerPage = 10;

  @override
  void initState() {
    super.initState();
    print(
      '🎬 AvailableExercisesScreen initState: level=${widget.level.apiValue}, contentType=${widget.contentType.apiValue}',
    );
    _fetchData();
  }

  @override
  void didUpdateWidget(AvailableExercisesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    print(
      '🔄 AvailableExercisesScreen didUpdateWidget: old(${oldWidget.level.apiValue}, ${oldWidget.contentType.apiValue}) -> new(${widget.level.apiValue}, ${widget.contentType.apiValue})',
    );
    // Refetch data if level or contentType changed
    if (oldWidget.level != widget.level ||
        oldWidget.contentType != widget.contentType) {

      _fetchData();
    }
  }

  void _fetchData() {
    // Check if we already have categories in state
    final currentState = context.read<WritingPracticeBloc>().state;

    // Try to find matching category from existing categories first
    final matchingCategory =
        currentState.categories.where((cat) {
          return cat.level == widget.level.apiValue &&
              cat.category == widget.contentType.apiValue;
        }).firstOrNull;

    if (matchingCategory != null) {
      // Directly fetch exercises without calling getCategories
      _fetchExercises(matchingCategory.id);
    } else {

      // Step 1: Fetch categories to get categoryId
      context.read<WritingPracticeBloc>().add(
        WritingPracticeEvent.getCategories(
          type: 'paragraph',
          level: widget.level.apiValue,
          category: widget.contentType.apiValue,
        ),
      );
    }
  }

  void _fetchExercises(int categoryId) {
    // Step 2: Fetch exercises list using categoryId
    context.read<WritingPracticeBloc>().add(
      WritingPracticeEvent.getExercises(categoryId: categoryId),
    );
  }

  List<String> _getAvailableTopics() {
    return [
      'Everyday Life',
      'Health & Medicine',
      'Personal & Communication',
      'Public Services',
      'School & Education',
      'Shopping & Money',
      'Transportation & Travel',
      'Work & Business',
    ];
  }

  List<WritingExerciseListItem> _getFilteredExercises(
    List<WritingExerciseListItem> exercises,
  ) {
    return exercises.where((exercise) {
      // Filter by topic (additionalInfo)
      if (_selectedTopic.isNotEmpty) {
        if (exercise.additionalInfo != _selectedTopic) {
          return false;
        }
      }

      // Filter by status
      if (_selectedStatus != null) {
        if (_mapStatus(exercise.status) != _selectedStatus) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  ExerciseTopic _mapAdditionalInfoToTopic(String? additionalInfo) {
    if (additionalInfo == null || additionalInfo.isEmpty) {
      return ExerciseTopic.all;
    }

    for (final topic in ExerciseTopic.values) {
      if (topic.displayName.toLowerCase() == additionalInfo.toLowerCase()) {
        return topic;
      }
    }

    return ExerciseTopic.all;
  }

  ExerciseStatus _mapStatus(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return ExerciseStatus.completed;
      case 'in_progress':
      case 'inprogress':
        return ExerciseStatus.inProgress;
      case 'new':
        return ExerciseStatus.isNew;
      default:
        return ExerciseStatus.notStarted;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'Available Exercises',
        backgroundColor: const Color(0xFFF9B208).withValues(alpha: 0.1),
        foregroundColor: AppColors.black,
        titleColor: AppColors.black,
        centerTitle: true,
      ),
      body: BlocConsumer<WritingPracticeBloc, WritingPracticeState>(
        listener: (context, state) {
          // When categories are loaded, fetch exercises using the first category's ID
          if (state.categories.isNotEmpty &&
              state.exercises.isEmpty &&
              !state.isLoading) {
            _fetchExercises(state.categories.first.id);
          }

          // Show error if any
          if (state.failure != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.failure?.message ?? 'Error occurred'),
              ),
            );
          }
        },
        builder: (context, state) {
          // Show loading while fetching
          if (state.isLoading) {
            return const Loading();
          }

          // Show empty state if no exercises
          if (state.exercises.isEmpty) {
            return const EmptyStateWidget();
          }

          return Column(
            children: [
              // Filters Section
              FiltersSectionWidget(
                selectedTopic: _selectedTopic,
                selectedStatus: _selectedStatus,
                availableTopics: _getAvailableTopics(), 
                onTopicChanged: (topic) {
                  setState(() {
                    _selectedTopic = topic;
                    _currentPage = 1; 
                  });
                },
                onStatusChanged: (status) {
                  setState(() {
                    _selectedStatus = status;
                    _currentPage = 1; 
                  });
                },
              ),

              // Exercise List
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: _getFilteredExercises(state.exercises).length,
                  separatorBuilder:
                      (context, index) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final filteredExercises = _getFilteredExercises(state.exercises);
                    final exercise = filteredExercises[index];
                    // Map WritingExerciseListItem to WritingExercise for widget
                    final exerciseForWidget = WritingExercise(
                      id: exercise.id.toString(),
                      title: exercise.title,
                      vietnameseText: exercise.description,
                      sentences: [],
                      topic: _mapAdditionalInfoToTopic(exercise.additionalInfo),
                      status: _mapStatus(exercise.status),
                      attempts: exercise.attemptCount,
                      createdAt:
                          exercise.timestamp.isNotEmpty
                              ? exercise.timestamp
                              : 'Never',
                    );

                    return ExerciseCardWidget(
                      exercise: exerciseForWidget,
                      onStartExercise: () {
                        // Navigate to exercise detail with exerciseId
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => ExerciseDetailScreen(
                                  exerciseId: exercise.id,
                                ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              // Pagination
              PaginationSectionWidget(
                currentPage: _currentPage,
                totalItems: _getFilteredExercises(state.exercises).length,
                itemsPerPage: _itemsPerPage,
                onPageChanged: (page) {
                  setState(() {
                    _currentPage = page;
                  });
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
