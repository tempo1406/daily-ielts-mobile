import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ielts_learning/core/di/injection.dart';
import 'package:ielts_learning/core/services/audio/pronunciation_service.dart';
import 'package:ielts_learning/models/enums/vocabulary_type.dart';
import 'package:ielts_learning/models/vocabulary_model.dart';
import 'package:ielts_learning/screens/flash_card/bloc/flashcard_bloc.dart';
import 'package:ielts_learning/screens/flash_card/widgets/vocabulary_detail_sheet.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:flutter_animate/flutter_animate.dart';

class VocabularyTableWidget extends StatelessWidget {
  final List<VocabularyModel> vocabularies;

  const VocabularyTableWidget({super.key, required this.vocabularies});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      itemCount: vocabularies.length,
      itemBuilder: (context, index) {
        final vocabulary = vocabularies[index];
        return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _VocabularyTableItem(vocabulary: vocabulary, index: index),
            )
            .animate()
            .fadeIn(duration: 300.ms, delay: (index * 30).ms)
            .slideX(
              begin: 0.1,
              end: 0,
              duration: 300.ms,
              delay: (index * 30).ms,
            );
      },
    );
  }
}

class _VocabularyTableItem extends StatefulWidget {
  final VocabularyModel vocabulary;
  final int index;

  const _VocabularyTableItem({required this.vocabulary, required this.index});

  @override
  State<_VocabularyTableItem> createState() => _VocabularyTableItemState();
}

class _VocabularyTableItemState extends State<_VocabularyTableItem> {
  final PronunciationService _pronunciationService =
      getIt<PronunciationService>();
  bool _isPlayingAudio = false;

  Color _getStatusColor() {
    switch (widget.vocabulary.status) {
      case VocabularyStatusEnum.all:
        return Colors.grey;
      case VocabularyStatusEnum.learned:
        return Colors.green;
      case VocabularyStatusEnum.learning:
        return Colors.orange;
    }
  }

  IconData _getStatusIcon() {
    switch (widget.vocabulary.status) {
      case VocabularyStatusEnum.all:
        return Icons.grid_view_rounded;
      case VocabularyStatusEnum.learned:
        return Icons.check_circle_rounded;
      case VocabularyStatusEnum.learning:
        return Icons.school_rounded;
    }
  }

  Future<void> _playPronunciation() async {
    setState(() => _isPlayingAudio = true);

    await _pronunciationService.play(
      text: widget.vocabulary.keyword,
      lang: 'en',
      onComplete: () {
        if (mounted) setState(() => _isPlayingAudio = false);
      },
      onError: (error) {
        if (mounted) {
          setState(() => _isPlayingAudio = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Cannot play pronunciation: $error'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor();

    return GestureDetector(
      onTap: () => VocabularyDetailSheet.show(context, widget.vocabulary),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: statusColor.withAlpha((0.2 * 255).toInt()),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: statusColor.withAlpha((0.1 * 255).toInt()),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Main Row
            Row(
              children: [
                // Index Badge
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: statusColor.withAlpha((0.15 * 255).toInt()),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      '${widget.index + 1}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // Word Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.vocabulary.keyword,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          // Pronunciation button
                          if (widget.vocabulary.details.pronunciation != null)
                            GestureDetector(
                              onTap: _playPronunciation,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withAlpha(
                                    (0.1 * 255).toInt(),
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child:
                                    _isPlayingAudio
                                        ? SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor: AlwaysStoppedAnimation(
                                              AppColors.primary,
                                            ),
                                          ),
                                        )
                                        : Icon(
                                          Icons.volume_up_rounded,
                                          color: AppColors.primary,
                                          size: 16,
                                        ),
                              ),
                            ),
                          const SizedBox(width: 8),
                          // Status Badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withAlpha(
                                (0.15 * 255).toInt(),
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _getStatusIcon(),
                                  size: 12,
                                  color: statusColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  widget.vocabulary.status.value.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: statusColor,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      if (widget.vocabulary.details.meaning != null)
                        Text(
                          widget.vocabulary.details.meaning!,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary.withAlpha(
                              (0.8 * 255).toInt(),
                            ),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      if (widget.vocabulary.details.pronunciation != null)
                        Text(
                          widget.vocabulary.details.pronunciation!,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textSecondary.withAlpha(
                              (0.6 * 255).toInt(),
                            ),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Quick Actions Row
            Row(
              children: [
                // Status Quick Buttons
                Expanded(
                  child: Row(
                    children: [
                      _QuickStatusButton(
                        label: 'Learning',
                        icon: Icons.school_rounded,
                        color: Colors.orange,
                        isSelected:
                            widget.vocabulary.status ==
                            VocabularyStatusEnum.learning,
                        onTap: () {
                          if (widget.vocabulary.status !=
                              VocabularyStatusEnum.learning) {
                            context.read<FlashcardBloc>().add(
                              FlashcardEvent.updateVocabularyStatus(
                                widget.vocabulary.id,
                                VocabularyStatusEnum.learning,
                              ),
                            );
                          }
                        },
                      ),
                      const SizedBox(width: 6),
                      _QuickStatusButton(
                        label: 'Learned',
                        icon: Icons.check_circle_rounded,
                        color: Colors.green,
                        isSelected:
                            widget.vocabulary.status ==
                            VocabularyStatusEnum.learned,
                        onTap: () {
                          if (widget.vocabulary.status !=
                              VocabularyStatusEnum.learned) {
                            context.read<FlashcardBloc>().add(
                              FlashcardEvent.updateVocabularyStatus(
                                widget.vocabulary.id,
                                VocabularyStatusEnum.learned,
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // Delete Button
                _ActionButton(
                  icon: Icons.delete_rounded,
                  color: Colors.red,
                  onTap: () => _showDeleteDialog(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text(
              'Delete Vocabulary',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            content: Text(
              'Are you sure you want to delete "${widget.vocabulary.keyword}"?',
              style: const TextStyle(fontSize: 15),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text(
                  'Cancel',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  // TODO: Implement delete functionality
                  // Uncomment when delete event is added to FlashcardBloc
                  // context.read<FlashcardBloc>().add(
                  //   FlashcardEvent.deleteVocabulary(widget.vocabulary.id),
                  // );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Deleted "${widget.vocabulary.keyword}"'),
                      backgroundColor: Colors.red,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                child: const Text(
                  'Delete',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.red,
                  ),
                ),
              ),
            ],
          ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withAlpha((0.1 * 255).toInt()),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 22, color: color),
      ),
    );
  }
}

class _QuickStatusButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _QuickStatusButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color:
                isSelected
                    ? color.withAlpha((0.15 * 255).toInt())
                    : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color:
                  isSelected
                      ? color.withAlpha((0.4 * 255).toInt())
                      : Colors.grey.shade300,
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: isSelected ? color : Colors.grey.shade600,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? color : Colors.grey.shade700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
