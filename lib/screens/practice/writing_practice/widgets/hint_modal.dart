import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import '../../../../core/configs/env_config.dart';
import '../../../../helpers/constants/writing_practice_constant.dart';
import '../../../../models/writing_practice_model.dart';

class HintModal extends StatefulWidget {
  final HintItem hint;

  const HintModal({super.key, required this.hint});

  @override
  State<HintModal> createState() => _HintModalState();
}

class _HintModalState extends State<HintModal> {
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
    return Container(
      margin: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: WritingShadows.medium,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: WritingColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const Icon(
                  Icons.lightbulb,
                  color: WritingColors.accent,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text('Hint', style: WritingTextStyles.heading2),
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

          // Hint content
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Phrase
                Container(
                  padding: const EdgeInsets.all(16),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: WritingColors.accent.withOpacity(0.1),
                    borderRadius: WritingBorderRadius.medium,
                    border: Border.all(
                      color: WritingColors.accent.withOpacity(0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.hint.phrase,
                        style: WritingTextStyles.heading2.copyWith(
                          color: WritingColors.accent,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: WritingBorderRadius.small,
                            ),
                            child: Text(
                              widget.hint.type,
                              style: WritingTextStyles.caption.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (widget.hint.pronunciation != null &&
                              widget.hint.pronunciation!.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap:
                                  () => _playPronunciation(widget.hint.phrase),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: WritingBorderRadius.small,
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.volume_up,
                                      size: 14,
                                      color: WritingColors.accent,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '/${widget.hint.pronunciation}/',
                                      style: WritingTextStyles.caption.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: WritingColors.accent,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Meaning
                Text(
                  'Meaning:',
                  style: WritingTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(widget.hint.meaning, style: WritingTextStyles.bodyMedium),
                const SizedBox(height: 16),

                // Example
                Text(
                  'Example:',
                  style: WritingTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: WritingColors.containerBg,
                    borderRadius: WritingBorderRadius.small,
                    border: Border.all(color: WritingColors.border),
                  ),
                  child: Text(
                    widget.hint.example,
                    style: WritingTextStyles.bodySmall.copyWith(
                      fontStyle: FontStyle.italic,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Add to List button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Added to your list'),
                          duration: Duration(seconds: 1),
                          backgroundColor: WritingColors.success,
                        ),
                      );
                    },
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add to List'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: WritingColors.accent,
                      side: const BorderSide(color: WritingColors.accent),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: WritingBorderRadius.medium,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Close button
                SizedBox(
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
              ],
            ),
          ),

          // Bottom safe area
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }
}
