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
import 'ielts_task_screen.dart';

class IELTSExercisesScreen extends StatefulWidget {
  final WritingLevel level;
  final IELTSTask task;

  const IELTSExercisesScreen({
    super.key,
    required this.level,
    required this.task,
  });

  @override
  State<IELTSExercisesScreen> createState() => _IELTSExercisesScreenState();
}

class _IELTSExercisesScreenState extends State<IELTSExercisesScreen> {
  Task1Type _selectedTask1Type = Task1Type.all;
  String _selectedTopic = '';
  ExerciseStatus? _selectedStatus;
  int _currentPage = 1;
  final int _itemsPerPage = 10;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  @override
  void didUpdateWidget(IELTSExercisesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Refetch data if level or task changed
    if (oldWidget.level != widget.level || oldWidget.task != widget.task) {
      _fetchData();
    }
  }

  void _fetchData() {
    context.read<WritingPracticeBloc>().add(
      WritingPracticeEvent.getCategories(
        type: 'ielts',
        level: widget.level.apiValue,
        category: widget.task.apiValue,
      ),
    );
  }

  void _fetchExercises(int categoryId) {
    context.read<WritingPracticeBloc>().add(
      WritingPracticeEvent.getExercises(categoryId: categoryId),
    );
  }

  List<String> _getAvailableTopics(List<WritingExerciseListItem> exercises) {
    final topics = <String>{};
    for (var exercise in exercises) {
      if (exercise.additionalInfo != null &&
          exercise.additionalInfo!.isNotEmpty) {
        topics.add(exercise.additionalInfo!);
      }
    }
    return topics.toList()..sort();
  }

  List<WritingExerciseListItem> _getFilteredExercises(
    List<WritingExerciseListItem> exercises,
  ) {
    return exercises.where((exercise) {
      // Filter by Task1Type (chart type) - only for Task 1
      if (widget.task == IELTSTask.task1 &&
          _selectedTask1Type != Task1Type.all) {
        // Match additionalInfo with selected type
        final exerciseType = exercise.additionalInfo?.toLowerCase() ?? '';
        final selectedType = _selectedTask1Type.displayName.toLowerCase();

        if (!exerciseType.contains(selectedType.replaceAll(' chart', ''))) {
          return false;
        }
      }

      if (_selectedStatus != null) {
        if (_mapStatus(exercise.status) != _selectedStatus) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  // Helper method to map API status string to ExerciseStatus enum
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
                availableTopics: _getAvailableTopics(
                  state.exercises,
                ), 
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
                // IELTS-specific fields
                selectedTask1Type:
                    widget.task == IELTSTask.task1 ? _selectedTask1Type : null,
                onTask1TypeChanged:
                    widget.task == IELTSTask.task1
                        ? (type) {
                          setState(() {
                            _selectedTask1Type = type;
                            _currentPage = 1;
                          });
                        }
                        : null,
                showTask1TypeFilter:
                    widget.task == IELTSTask.task1, 
                showTopicFilter:
                    false, 
              ),

              // Exercise List
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: _getFilteredExercises(state.exercises).length,
                  separatorBuilder:
                      (context, index) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final filteredExercises = _getFilteredExercises(
                      state.exercises,
                    );
                    final exercise = filteredExercises[index];
                    final exerciseForWidget = WritingExercise(
                      id: exercise.id.toString(),
                      title: exercise.title,
                      vietnameseText: exercise.description,
                      sentences: [],
                      topic:
                          widget.task == IELTSTask.task1
                              ? ExerciseTopic.scienceTechnology
                              : ExerciseTopic.schoolEducation,
                      status: _mapStatus(exercise.status),
                      attempts: exercise.attemptCount,
                      createdAt:
                          exercise.timestamp.isNotEmpty
                              ? exercise.timestamp
                              : 'Never',
                    );

                    // Determine task type for IELTS exercises
                    String? taskType =
                        widget.task == IELTSTask.task1 ? 'Task 1' : 'Task 2';
                    String? chartType =
                        exercise
                            .additionalInfo; 

                    return ExerciseCardWidget(
                      exercise: exerciseForWidget,
                      taskType: taskType,
                      chartType: chartType,
                      onStartExercise: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) =>
                                    IELTSTaskScreen(exerciseId: exercise.id),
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
