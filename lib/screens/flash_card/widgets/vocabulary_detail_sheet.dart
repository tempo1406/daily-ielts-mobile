import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ielts_learning/models/enums/vocabulary_type.dart';
import 'package:ielts_learning/models/vocabulary_model.dart';
import 'package:ielts_learning/screens/flash_card/bloc/flashcard_bloc.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class VocabularyDetailSheet extends StatelessWidget {
  final VocabularyModel vocabulary;

  const VocabularyDetailSheet({super.key, required this.vocabulary});

  static void show(BuildContext context, VocabularyModel vocabulary) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => VocabularyDetailSheet(vocabulary: vocabulary),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.textSecondary.withAlpha((0.3 * 255).toInt()),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              vocabulary.keyword,
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                            if (vocabulary.details.pronunciation != null)
                              Text(
                                vocabulary.details.pronunciation!,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.textSecondary.withAlpha(
                                    (0.8 * 255).toInt(),
                                  ),
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                          ],
                        ),
                      ),
                      _StatusBadge(status: vocabulary.status),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Type & Meaning
                  if (vocabulary.details.type != null)
                    _SectionHeader(
                      icon: Icons.category_rounded,
                      title: vocabulary.details.type!.toUpperCase(),
                    ),

                  if (vocabulary.details.meaning != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha((0.1 * 255).toInt()),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        vocabulary.details.meaning!,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],

                  // Example
                  if (vocabulary.details.example != null) ...[
                    const SizedBox(height: 24),
                    const _SectionHeader(
                      icon: Icons.format_quote_rounded,
                      title: 'Example',
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.grey.shade200,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        vocabulary.details.example!,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textPrimary.withAlpha(
                            (0.8 * 255).toInt(),
                          ),
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],

                  // Synonyms
                  if (vocabulary.details.synonyms.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    const _SectionHeader(
                      icon: Icons.lightbulb_rounded,
                      title: 'Synonyms',
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children:
                          vocabulary.details.synonyms
                              .map(
                                (word) =>
                                    _WordChip(word: word, color: Colors.blue),
                              )
                              .toList(),
                    ),
                  ],

                  // Antonyms
                  if (vocabulary.details.antonyms.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    const _SectionHeader(
                      icon: Icons.compare_arrows_rounded,
                      title: 'Antonyms',
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children:
                          vocabulary.details.antonyms
                              .map(
                                (word) =>
                                    _WordChip(word: word, color: Colors.red),
                              )
                              .toList(),
                    ),
                  ],

                  // Related Words
                  if (vocabulary.details.relatedWords.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    const _SectionHeader(
                      icon: Icons.link_rounded,
                      title: 'Related Words',
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children:
                          vocabulary.details.relatedWords
                              .map(
                                (word) =>
                                    _WordChip(word: word, color: Colors.green),
                              )
                              .toList(),
                    ),
                  ],

                  const SizedBox(height: 32),

                  // Status Update Buttons
                  _StatusUpdateButtons(vocabulary: vocabulary),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class _WordChip extends StatelessWidget {
  final String word;
  final Color color;

  const _WordChip({required this.word, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withAlpha((0.1 * 255).toInt()),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withAlpha((0.3 * 255).toInt()),
          width: 1,
        ),
      ),
      child: Text(
        word,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: color.withAlpha((0.8 * 255).toInt()),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final VocabularyStatusEnum status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color = Colors.orange;
    IconData icon = Icons.school_rounded;

    switch (status) {
      case VocabularyStatusEnum.all:
        color = Colors.grey;
        icon = Icons.grid_view_rounded;
        break;
      case VocabularyStatusEnum.learning:
        color = Colors.orange;
        icon = Icons.school_rounded;
        break;
      case VocabularyStatusEnum.learned:
        color = Colors.green;
        icon = Icons.check_circle_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withAlpha((0.1 * 255).toInt()),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withAlpha((0.3 * 255).toInt()),
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            status.value.toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusUpdateButtons extends StatelessWidget {
  final VocabularyModel vocabulary;

  const _StatusUpdateButtons({required this.vocabulary});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Update Status',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatusButton(
                label: 'Learning',
                icon: Icons.school_rounded,
                color: Colors.orange,
                isSelected: vocabulary.status == VocabularyStatusEnum.learning,
                onTap: () {
                  context.read<FlashcardBloc>().add(
                    FlashcardEvent.updateVocabularyStatus(
                      vocabulary.id,
                      VocabularyStatusEnum.learning,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatusButton(
                label: 'Learned',
                icon: Icons.check_circle_rounded,
                color: Colors.green,
                isSelected: vocabulary.status == VocabularyStatusEnum.learned,
                onTap: () {
                  context.read<FlashcardBloc>().add(
                    FlashcardEvent.updateVocabularyStatus(
                      vocabulary.id,
                      VocabularyStatusEnum.learned,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatusButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _StatusButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                isSelected
                    ? color
                    : AppColors.textSecondary.withAlpha((0.2 * 255).toInt()),
            width: 1.5,
          ),
          boxShadow:
              isSelected
                  ? [
                    BoxShadow(
                      color: color.withAlpha((0.3 * 255).toInt()),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ]
                  : null,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 24,
              color:
                  isSelected
                      ? Colors.white
                      : AppColors.textSecondary.withAlpha((0.6 * 255).toInt()),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color:
                    isSelected
                        ? Colors.white
                        : AppColors.textSecondary.withAlpha(
                          (0.8 * 255).toInt(),
                        ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
