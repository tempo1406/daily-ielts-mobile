import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:ielts_learning/data/repositories/vocabulary_repository.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:ielts_learning/models/enums/vocabulary_type.dart';

import '../../../../core/configs/env_config.dart';
import '../../../../helpers/constants/writing_practice_constant.dart';
import '../../../../models/writing_practice_model.dart';

class DictionaryModal extends StatefulWidget {
  final List<VocabularyItem> vocabularyItems;
  final VocabularyRepository vocabularyRepository;

  const DictionaryModal({
    super.key,
    required this.vocabularyItems,
    required this.vocabularyRepository,
  });

  @override
  State<DictionaryModal> createState() => _DictionaryModalState();
}

class _DictionaryModalState extends State<DictionaryModal> {
  final Set<String> _existingKeywords = {};
  bool _isCheckingExisting = true;

  @override
  void initState() {
    super.initState();
    _loadExistingVocabularies();
  }

  Future<void> _loadExistingVocabularies() async {
    try {
      final res = await widget.vocabularyRepository.getVocabularies(
        page: 1,
        limit: 1000, 
        status: VocabularyStatusEnum.all,
        forceRefresh: true,
      );

      res.fold(onSuccess: (success) {
        final list = success.data.data;
        _existingKeywords.addAll(
          list.map((e) => e.keyword.toLowerCase()),
        );

        for (var i = 0; i < widget.vocabularyItems.length; i++) {
          final w = widget.vocabularyItems[i];
          if (_existingKeywords.contains(w.word.toLowerCase())) {
            widget.vocabularyItems[i] = w.copyWith(isAddedToList: true);
          }
        }
      }, onFailure: (failure) {
      });
    } catch (_) {
    } finally {
      if (mounted) setState(() => _isCheckingExisting = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: WritingBorderRadius.large),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: WritingColors.background,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(WritingBorderRadius.large.topLeft.x),
                  topRight: Radius.circular(
                    WritingBorderRadius.large.topRight.x,
                  ),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.book, color: WritingColors.accent, size: 24),
                  const SizedBox(width: 12),
                  Text('Dictionary', style: WritingTextStyles.heading2),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                    color: WritingColors.textSecondary,
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Checking existing vocabularies indicator
            if (_isCheckingExisting)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: LinearProgressIndicator(
                  minHeight: 4,
                  color: WritingColors.accent,
                  backgroundColor: WritingColors.containerBg,
                ),
              ),

            // Vocabulary List
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: widget.vocabularyItems.length,
                separatorBuilder: (context, index) => const Divider(height: 24),
                itemBuilder: (context, index) {
                  final item = widget.vocabularyItems[index];
                  return _VocabularyCard(
                    item: item,
                    vocabularyRepository: widget.vocabularyRepository,
                    onItemUpdated: (updatedItem) {
                      setState(() {
                        widget.vocabularyItems[index] = updatedItem;
                      });
                    },
                  );
                },
              ),
            ),

            const Divider(height: 1),

            // Close Button
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: WritingColors.accent,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: WritingBorderRadius.medium,
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Close',
                    style: WritingTextStyles.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                      color: WritingColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Vocabulary Card Widget
class _VocabularyCard extends StatefulWidget {
  final VocabularyItem item;
  final VocabularyRepository vocabularyRepository;
  final Function(VocabularyItem) onItemUpdated;

  const _VocabularyCard({
    required this.item,
    required this.vocabularyRepository,
    required this.onItemUpdated,
  });

  @override
  State<_VocabularyCard> createState() => _VocabularyCardState();
}

class _VocabularyCardState extends State<_VocabularyCard> {
  final Dio _dio = Dio();
  AudioPlayer? _player;
  File? _tempFile;

  @override
  void dispose() {
    _player?.dispose();
    try {
      if (_tempFile != null && _tempFile!.existsSync()) _tempFile!.deleteSync();
    } catch (_) {}
    super.dispose();
  }

  Future<void> _addVocabularyToList() async {
    if (widget.item.isAddedToList) return; 

    final updatedItem = widget.item.copyWith(isAddedToList: true);
    widget.onItemUpdated(updatedItem);

    // Show success message imediately
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${widget.item.word} added to your vocabulary list',
          ),
          duration: const Duration(seconds: 2),
          backgroundColor: WritingColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }

    // Run API call in background without awaiting
    _addVocabularyInBackground();
  }

  Future<void> _addVocabularyInBackground() async {
    try {
      // Call API to create vocabulary using the repository passed from parent
      final response = await widget.vocabularyRepository.createVocabulary(
        keyword: widget.item.word,
        meaning: widget.item.meaning,
        pronunciation: widget.item.pronunciation,
        type: widget.item.type,
        example: widget.item.example,
      );

      if (!mounted) return;

      if (!response.isSuccess) {
        final errorMessage = response.fold(
          onSuccess: (_) => 'Unknown error',
          onFailure: (failure) => failure.message,
        );

        final lower = errorMessage.toLowerCase();
        if (!lower.contains('already') || !lower.contains('exist')) {
          _showErrorSnackBar(errorMessage);
          if (mounted) {
            final revertedItem = widget.item.copyWith(isAddedToList: false);
            widget.onItemUpdated(revertedItem);
          }
        }
      }
    } catch (e) {
      if (!mounted) return;
      _showErrorSnackBar('Failed to add vocabulary: ${e.toString()}');
      if (mounted) {
        final revertedItem = widget.item.copyWith(isAddedToList: false);
        widget.onItemUpdated(revertedItem);
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: WritingColors.error,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _playPronunciation(String word) async {
    String lang = Localizations.localeOf(context).languageCode;
    const supported = ['en', 'vi', 'es', 'fr', 'de', 'ja', 'ko', 'zh'];
    if (!supported.contains(lang)) lang = 'en';

    final url =
        '${EnvConfig.baseUrl}/v1/tts?text=${Uri.encodeComponent(word)}&lang=$lang';

    try {
      final response = await _dio.get<List<int>>(
        url,
        options: Options(
          responseType: ResponseType.bytes,
          headers: {'accept': 'audio/mpeg'},
        ),
      );

      final bytes = Uint8List.fromList(response.data ?? []);
      if (bytes.isEmpty) throw Exception('No audio data');

      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/${word.replaceAll(RegExp(r"[^A-Za-z0-9]"), '_')}_${DateTime.now().millisecondsSinceEpoch}.mp3',
      );
      await file.writeAsBytes(bytes);

      await _player?.dispose();
      _player = AudioPlayer();
      _tempFile = file;

      await _player!.setFilePath(file.path);
      await _player!.play();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Cannot play pronunciation: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Word and type
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Word
                  Text(
                    item.word,
                    style: WritingTextStyles.heading3.copyWith(
                      color: WritingColors.accent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Pronunciation (if available)
                  if (item.pronunciation != null &&
                      item.pronunciation!.isNotEmpty) ...[
                    Row(
                      children: [
                        // Play icon
                        GestureDetector(
                          onTap: () => _playPronunciation(item.word),
                          child: const Icon(
                            Icons.volume_up,
                            size: 16,
                            color: WritingColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '/${item.pronunciation}/',
                          style: WritingTextStyles.bodySmall.copyWith(
                            color: WritingColors.textSecondary,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                  ],

                  // Type badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: WritingColors.containerBg,
                      borderRadius: WritingBorderRadius.small,
                    ),
                    child: Text(
                      item.type,
                      style: WritingTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Add to List button
            IconButton(
              onPressed: item.isAddedToList ? null : _addVocabularyToList,
              icon: Icon(
                item.isAddedToList
                    ? Icons.check_circle
                    : Icons.add_circle_outline,
                color:
                    item.isAddedToList
                        ? WritingColors.success
                        : WritingColors.accent,
              ),
              tooltip:
                  item.isAddedToList ? 'Already added' : 'Add to list',
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Meaning
        Text('Meaning: ${item.meaning}', style: WritingTextStyles.bodyMedium),
        const SizedBox(height: 8),

        // Example
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: WritingColors.containerBg,
            borderRadius: WritingBorderRadius.small,
            border: Border.all(color: WritingColors.border),
          ),
          child: RichText(
            text: TextSpan(
              style: WritingTextStyles.bodySmall.copyWith(
                fontStyle: FontStyle.italic,
              ),
              children: [
                const TextSpan(
                  text: 'Example: ',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontStyle: FontStyle.normal,
                  ),
                ),
                TextSpan(text: item.example),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
