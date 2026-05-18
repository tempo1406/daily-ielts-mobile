import 'package:flutter/material.dart';
import 'package:ielts_learning/models/listening_practice_model.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class ListenAndReadSettingsBottomSheet extends StatefulWidget {
  final String? selectedLanguage;
  final bool showTranslation;
  final Function(String?) onLanguageSelected;
  final Function(bool) onTranslationToggled;
  final List<LessonListeningPractice> lessons;
  final Function(List<LessonListeningPractice>)? onPlaylistChanged;
  final Function(int)? onLessonSelected;
  final int? currentLessonId;

  const ListenAndReadSettingsBottomSheet({
    super.key,
    required this.selectedLanguage,
    required this.showTranslation,
    required this.onLanguageSelected,
    required this.onTranslationToggled,
    required this.lessons,
    this.onPlaylistChanged,
    this.onLessonSelected,
    this.currentLessonId,
  });

  static void show(
    BuildContext context, {
    required String? selectedLanguage,
    required bool showTranslation,
    required Function(String?) onLanguageSelected,
    required Function(bool) onTranslationToggled,
    required List<LessonListeningPractice> lessons,
    int? currentLessonId,
    Function(List<LessonListeningPractice>)? onPlaylistChanged,
    Function(int)? onLessonSelected,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ListenAndReadSettingsBottomSheet(
        selectedLanguage: selectedLanguage,
        showTranslation: showTranslation,
        onLanguageSelected: onLanguageSelected,
        onTranslationToggled: onTranslationToggled,
        lessons: lessons,
        onPlaylistChanged: onPlaylistChanged,
        onLessonSelected: onLessonSelected,
        currentLessonId: currentLessonId,
      ),
    );
  }

  @override
  State<ListenAndReadSettingsBottomSheet> createState() => _ListenAndReadSettingsBottomSheetState();
}

class _ListenAndReadSettingsBottomSheetState extends State<ListenAndReadSettingsBottomSheet> {
  final List<String> _availableLanguages = [
    'Vietnamese',
    'Spanish',
    'French',
    'German',
    'Japanese',
    'Korean',
    'Chinese',
    'Italian',
    'Portuguese',
    'Russian',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Text(
                    'Settings',
                    style: AppStyle.headingSmall.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
            
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  _buildPlaylistOption(),
                  const Divider(height: 1),
                  _buildTranslationLanguageOption(),
                  const Divider(height: 1),
                  if (widget.selectedLanguage != null) ...[
                    _buildDisableTranslationOption(),
                    const Divider(height: 1),
                  ],
                ],
              ),
            ),
            
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaylistOption() {
    return ListTile(
      leading: const Icon(Icons.playlist_play, color: AppColors.blue),
      title: Text(
        'View playlist',
        style: AppStyle.bodyMedium.copyWith(
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        '${widget.lessons.length} lesson${widget.lessons.length != 1 ? 's' : ''}',
        style: AppStyle.bodySmall.copyWith(color: AppColors.textSecondary),
      ),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
      onTap: () {
        Navigator.of(context).pop();
        _showPlaylistDialog();
      },
    );
  }

  Widget _buildTranslationLanguageOption() {
    return ListTile(
      leading: const Icon(Icons.translate, color: AppColors.blue),
      title: Text(
        'Set translation language',
        style: AppStyle.bodyMedium.copyWith(
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        widget.selectedLanguage ?? 'Choose language for translations',
        style: AppStyle.bodySmall.copyWith(color: AppColors.textSecondary),
      ),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
      onTap: () {
        _showLanguageSelectionDialog();
      },
    );
  }

  Widget _buildDisableTranslationOption() {
    return ListTile(
      leading: const Icon(Icons.translate_outlined, color: AppColors.error),
      title: Text(
        'Disable translation',
        style: AppStyle.bodyMedium.copyWith(
          fontWeight: FontWeight.w500,
          color: AppColors.error,
        ),
      ),
      subtitle: Text(
        'Hide all translations',
        style: AppStyle.bodySmall.copyWith(color: AppColors.textSecondary),
      ),
      onTap: () {
        widget.onTranslationToggled(false);
        Navigator.of(context).pop();
      },
    );
  }

  void _showPlaylistDialog() {
    bool isShuffled = false;
    int? selectedLessonIndex;
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Row(
            children: [
              Expanded(
                child: Text(
                  'Playlist',
                  style: AppStyle.headingSmall.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  setDialogState(() {
                    widget.lessons.shuffle();
                    isShuffled = true;
                    selectedLessonIndex = null;
                  });
                  widget.onPlaylistChanged?.call(List<LessonListeningPractice>.from(widget.lessons));
                },
                icon: const Icon(Icons.shuffle, size: 18),
                label: const Text('Shuffle'),
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: widget.lessons.length,
              itemBuilder: (context, index) {
                final lesson = widget.lessons[index];
                final isCurrent = selectedLessonIndex != null 
                    ? selectedLessonIndex == index
                    : (isShuffled 
                        ? index == 0 
                        : (widget.currentLessonId != null && widget.currentLessonId == lesson.id));
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isCurrent ? AppColors.blue.withOpacity(0.2) : AppColors.blue.withOpacity(0.1),
                    child: Text(
                      '${index + 1}',
                      style: AppStyle.labelMedium.copyWith(
                        color: isCurrent ? AppColors.blue : AppColors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    lesson.title,
                    style: AppStyle.bodyMedium.copyWith(
                      fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                      color: isCurrent ? AppColors.blue : AppColors.textPrimary,
                    ),
                  ),
                  onTap: () {
                    setDialogState(() {
                      selectedLessonIndex = index;
                    });
                    widget.onLessonSelected?.call(index);
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Close',
                style: AppStyle.bodyMedium.copyWith(color: AppColors.blue),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguageSelectionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Select Translation Language',
          style: AppStyle.headingSmall.copyWith(fontWeight: FontWeight.bold),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: _availableLanguages.length,
            itemBuilder: (context, index) {
              final language = _availableLanguages[index];
              final isSelected = widget.selectedLanguage == language;
              
              return ListTile(
                title: Text(
                  language,
                  style: AppStyle.bodyMedium.copyWith(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? AppColors.blue : AppColors.textPrimary,
                  ),
                ),
                trailing: isSelected 
                  ? const Icon(Icons.check, color: AppColors.blue)
                  : null,
                onTap: () {
                  widget.onLanguageSelected(language);
                  Navigator.of(context).pop();
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: AppStyle.bodyMedium.copyWith(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}