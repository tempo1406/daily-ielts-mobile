import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ielts_learning/screens/flash_card/bloc/flashcard_bloc.dart';
import 'package:ielts_learning/screens/flash_card/widgets/empty_state_widget.dart';
import 'package:ielts_learning/screens/flash_card/widgets/filter_chips_widget.dart';
import 'package:ielts_learning/screens/flash_card/widgets/swipeable_flashcard_widget.dart';
import 'package:ielts_learning/screens/flash_card/widgets/vocabulary_table_widget.dart';
import 'package:ielts_learning/screens/flash_card/widgets/vocabulary_detail_sheet.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

enum ViewMode { list, swipe }

class FlashcardDetailScreen extends StatefulWidget {
  final String collectionId;

  const FlashcardDetailScreen({super.key, required this.collectionId});

  @override
  State<FlashcardDetailScreen> createState() => _FlashcardDetailScreenState();
}

class _FlashcardDetailScreenState extends State<FlashcardDetailScreen> {
  ViewMode _viewMode = ViewMode.list;
  int _currentCardIndex = 0;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FlashcardBloc, FlashcardState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Column(
              children: [
                // Header
                _buildHeader(context),
                const SizedBox(height: 20),

                // Filter Chips
                BlocBuilder<FlashcardBloc, FlashcardState>(
                  builder: (context, state) {
                    return FilterChipsWidget(
                      selectedStatus: state.selectedStatus,
                      onStatusChanged: (status) {
                        context.read<FlashcardBloc>().add(
                          FlashcardEvent.filterByStatus(status: status),
                        );
                        setState(() {
                          _currentCardIndex = 0;
                        });
                      },
                    );
                  },
                ),

                const SizedBox(height: 20),

                // Content
                Expanded(
                  child: BlocBuilder<FlashcardBloc, FlashcardState>(
                    builder: (context, state) {
                      if (state.isLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (state.failure != null) {
                        return _buildErrorState(context, state);
                      }

                      if (state.vocabularies.isEmpty) {
                        return EmptyStateWidget(
                          filterStatus: state.selectedStatus,
                        );
                      }

                      return _viewMode == ViewMode.list
                          ? _buildListView(state)
                          : _buildSwipeView(state);
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          // Back button
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha((0.05 * 255).toInt()),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 20,
                color: AppColors.textPrimary,
              ),
            ),
          ),

          const SizedBox(width: 16),

          // Title & Counter
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'My Vocabulary',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                BlocBuilder<FlashcardBloc, FlashcardState>(
                  builder: (context, state) {
                    if (_viewMode == ViewMode.swipe &&
                        state.vocabularies.isNotEmpty) {
                      return Text(
                        '${_currentCardIndex + 1} / ${state.vocabularies.length}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      );
                    }
                    return Text(
                      '${state.vocabularies.length} ${state.vocabularies.length == 1 ? 'word' : 'words'}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary.withAlpha(
                          (0.6 * 255).toInt(),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          // View Mode Toggle
          BlocBuilder<FlashcardBloc, FlashcardState>(
            builder: (context, state) {
              if (state.vocabularies.isEmpty) return const SizedBox();

              return Row(
                children: [
                  _ViewModeButton(
                    icon: Icons.view_list_rounded,
                    isActive: _viewMode == ViewMode.list,
                    onTap:
                        () => setState(() {
                          _viewMode = ViewMode.list;
                        }),
                  ),
                  const SizedBox(width: 8),
                  _ViewModeButton(
                    icon: Icons.style_rounded,
                    isActive: _viewMode == ViewMode.swipe,
                    onTap:
                        () => setState(() {
                          _viewMode = ViewMode.swipe;
                          _currentCardIndex = 0;
                        }),
                  ),
                  const SizedBox(width: 8),
                  _RefreshButton(
                    isLoading: state.isLoading,
                    onTap: () {
                      context.read<FlashcardBloc>().add(
                        const FlashcardEvent.refreshVocabularies(),
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildListView(FlashcardState state) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<FlashcardBloc>().add(
          const FlashcardEvent.refreshVocabularies(),
        );
        await Future.delayed(const Duration(seconds: 1));
      },
      child: VocabularyTableWidget(vocabularies: state.vocabularies),
    );
  }

  Widget _buildSwipeView(FlashcardState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SwipeableFlashcardWidget(
        vocabularies: state.vocabularies,
        currentIndex: _currentCardIndex,
        onIndexChanged: (index) {
          setState(() {
            _currentCardIndex = index;
          });
        },
        onTap: (vocabulary) {
          VocabularyDetailSheet.show(context, vocabulary);
        },
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, FlashcardState state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 64,
            color: Colors.red.withAlpha((0.6 * 255).toInt()),
          ),
          const SizedBox(height: 16),
          Text(
            'Oops! Something went wrong',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary.withAlpha((0.8 * 255).toInt()),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              state.failure!.message,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: AppColors.textSecondary.withAlpha((0.6 * 255).toInt()),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              context.read<FlashcardBloc>().add(
                const FlashcardEvent.loadVocabularies(),
              );
            },
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Try Again'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ViewModeButton extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  const _ViewModeButton({
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color:
                  isActive
                      ? AppColors.primary.withAlpha((0.3 * 255).toInt())
                      : Colors.black.withAlpha((0.05 * 255).toInt()),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          icon,
          size: 20,
          color: isActive ? Colors.white : AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _RefreshButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onTap;

  const _RefreshButton({required this.isLoading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha((0.05 * 255).toInt()),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          Icons.refresh_rounded,
          size: 20,
          color:
              isLoading
                  ? AppColors.textSecondary.withAlpha((0.3 * 255).toInt())
                  : AppColors.primary,
        ),
      ),
    );
  }
}
