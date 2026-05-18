import 'package:flutter/material.dart';
import 'package:ielts_learning/helpers/enums/writing_practice_enum.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class FiltersSectionWidget extends StatelessWidget {
  final String selectedTopic; 
  final ExerciseStatus? selectedStatus;
  final ValueChanged<String> onTopicChanged;
  final ValueChanged<ExerciseStatus?> onStatusChanged;
  final List<String> availableTopics; 
  // Optional fields for IELTS exercises
  final Task1Type? selectedTask1Type;
  final ValueChanged<Task1Type>? onTask1TypeChanged;
  final bool showTask1TypeFilter;
  final bool showTopicFilter; 

  const FiltersSectionWidget({
    super.key,
    required this.selectedTopic,
    required this.selectedStatus,
    required this.onTopicChanged,
    required this.onStatusChanged,
    required this.availableTopics,
    this.selectedTask1Type,
    this.onTask1TypeChanged,
    this.showTask1TypeFilter = false,
    this.showTopicFilter = true, 
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Filter Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: AppColors.gradientOrangeLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.filter_list_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Filter Exercises',
                style: AppStyle.subHeadingMedium.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Filter Dropdowns
          Row(
            children: [
              // Task1Type Filter (only for IELTS Task 1)
              if (showTask1TypeFilter &&
                  selectedTask1Type != null &&
                  onTask1TypeChanged != null) ...[
                Expanded(
                  child: FilterDropdownWidget(
                    label: 'Type',
                    icon: Icons.topic_rounded,
                    value: selectedTask1Type!.displayName,
                    items:
                        Task1Type.values
                            .map((type) => type.displayName)
                            .toList(),
                    onChanged: (value) {
                      final type = Task1Type.values.firstWhere(
                        (t) => t.displayName == value,
                      );
                      onTask1TypeChanged!(type);
                    },
                  ),
                ),
                const SizedBox(width: 12),
              ],
              // Topic Filter (only for Paragraph Writing and Task 2, not Task 1)
              if (showTopicFilter && !showTask1TypeFilter)
                Expanded(
                  child: FilterDropdownWidget(
                    label: 'Topic',
                    icon: Icons.topic_rounded,
                    value: selectedTopic.isEmpty ? 'All' : selectedTopic,
                    items: ['All', ...availableTopics],
                    onChanged: (value) {
                      onTopicChanged(value == 'All' ? '' : value);
                    },
                  ),
                ),
              const SizedBox(width: 12),
              // Status Filter
              Expanded(
                child: FilterDropdownWidget(
                  label: 'Status',
                  icon: Icons.check_circle_outline_rounded,
                  value: selectedStatus?.displayName ?? 'All',
                  items: [
                    'All',
                    ...ExerciseStatus.values.map(
                      (status) => status.displayName,
                    ),
                  ],
                  onChanged: (value) {
                    if (value == 'All') {
                      onStatusChanged(null);
                    } else {
                      final status = ExerciseStatus.values.firstWhere(
                        (status) => status.displayName == value,
                      );
                      onStatusChanged(status);
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Filter Dropdown
class FilterDropdownWidget extends StatelessWidget {
  final String label;
  final IconData icon;
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  const FilterDropdownWidget({
    super.key,
    required this.label,
    required this.icon,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: AppColors.textSecondary),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppStyle.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.backgroundSecondary,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border.withOpacity(0.5)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              style: AppStyle.bodyMedium.copyWith(color: AppColors.textPrimary),
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.textSecondary,
                size: 20,
              ),
              borderRadius: BorderRadius.circular(12),
              onChanged: (newValue) {
                if (newValue != null) {
                  onChanged(newValue);
                }
              },
              items:
                  items.map((item) {
                    return DropdownMenuItem<String>(
                      value: item,
                      child: Text(item),
                    );
                  }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}
