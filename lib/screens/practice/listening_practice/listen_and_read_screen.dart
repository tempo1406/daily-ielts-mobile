import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:ielts_learning/models/listening_practice_model.dart';
import 'package:ielts_learning/models/study_time_model.dart';
import 'package:ielts_learning/core/services/study_time_tracker_service.dart';
import 'package:ielts_learning/screens/progress/bloc/study_time_bloc.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/custom_appbar.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/listen_and_read_settings_bottom_sheet.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/audio_player_controls.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/audio_transcript_section.dart';
import 'package:ielts_learning/core/services/translation_service.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:just_audio/just_audio.dart';

class ListenAndReadScreen extends StatefulWidget {
  final LessonListeningPractice lesson;
  final List<LessonListeningPractice>? playlist;
  final int initialIndex;

  const ListenAndReadScreen({
    super.key,
    required this.lesson,
    this.playlist,
    this.initialIndex = 0,
  });

  @override
  State<ListenAndReadScreen> createState() => _ListenAndReadScreenState();
}

class _ListenAndReadScreenState extends State<ListenAndReadScreen> {
  late AudioPlayer _audioPlayer;
  late List<String> _transcriptSegments;
  late String _audioUrl;
  late List<LessonListeningPractice> _playlist;
  int _playlistIndex = 0;

  bool _isPlaying = false;
  double _currentProgress = 0.0;
  int _currentSegmentIndex = 0;
  int _totalDuration = 0;
  final int _segmentIntroOffset = 1;
  double _playbackSpeed = 1.0;
  String? _selectedLanguage;
  bool _showTranslation = false;
  final ScrollController _scrollController = ScrollController();
  final Map<int, GlobalKey> _segmentKeys = {};
  bool _hasAutoAdvanced = false;
  final TranslationService _translationService =
      GetIt.instance<TranslationService>();
  final Map<int, String> _translations =
      {}; // Cache translations by segment index
  bool _isTranslating = false;

  // Study time tracking
  late final StudyTimeTrackerService _tracker;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _initializeData();
    _setupAudioListener();

    // Start tracking study time
    _tracker = GetIt.instance<StudyTimeTrackerService>();
    _tracker.startSession(SkillType.listening);
  }

  @override
  void deactivate() {
    _saveStudyTime();
    super.deactivate();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _saveStudyTime() {
    final minutes = _tracker.endSession();
    if (minutes > 0 && mounted) {
      context.read<StudyTimeBloc>().add(
        StudyTimeEvent.addStudyTime(
          skill: SkillType.listening,
          minutes: minutes,
        ),
      );
    }
  }

  void _initializeData() {
    _playlist = widget.playlist ?? [widget.lesson];
    _playlistIndex =
        widget.playlist != null
            ? widget.initialIndex.clamp(0, _playlist.length - 1)
            : 0;

    // Load preferred translation language
    _selectedLanguage = _translationService.getPreferredLanguage();
    _showTranslation = _selectedLanguage != null;

    final currentLesson = _playlist[_playlistIndex];
    final questions = currentLesson.lessonDetailListening.questionsListening;

    if (questions.isNotEmpty) {
      _transcriptSegments = questions.map((q) => q.content).toList();
    } else {
      _transcriptSegments =
          currentLesson.lessonDetailListening.fullTranscription;
    }

    _audioUrl = currentLesson.lessonDetailListening.fullAudioUrl;

    for (int i = 0; i < _transcriptSegments.length; i++) {
      _segmentKeys[i] = GlobalKey();
    }

    if (questions.isNotEmpty) {
      final lastQuestion = questions.last;
      _totalDuration =
          double.tryParse(lastQuestion.timeEnd)?.ceil() ??
          (_transcriptSegments.length * 3);
    } else {
      _totalDuration = _transcriptSegments.length * 3;
    }

    _setAudioSource();
  }

  void _setupAudioListener() {
    _audioPlayer.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state.playing;
        });

        if (state.processingState == ProcessingState.completed &&
            _playlist.length > 1 &&
            !_hasAutoAdvanced) {
          _hasAutoAdvanced = true;
          final nextIndex = _playlistIndex + 1;
          if (nextIndex < _playlist.length) {
            Future.delayed(const Duration(milliseconds: 500), () {
              if (mounted) {
                _loadNextLessonAutomatically();
              }
            });
          }
        }
      }
    });

    _audioPlayer.positionStream.listen((position) {
      if (mounted) {
        final totalMs = _totalDuration * 1000;
        final progress = totalMs > 0 ? position.inMilliseconds / totalMs : 0.0;
        setState(() {
          _currentProgress = progress.clamp(0.0, 1.0);
        });

        _updateCurrentSegment(position.inSeconds);
      }
    });
  }

  Future<void> _loadNextLessonAutomatically() async {
    if (_playlistIndex < _playlist.length - 1) {
      _playlistIndex = _playlistIndex + 1;
      await _loadLessonAtPlaylistIndex(_playlistIndex);
    }
  }

  Future<void> _setAudioSource() async {
    try {
      await _audioPlayer.setUrl(_audioUrl);
      final duration = _audioPlayer.duration;
      if (duration != null && mounted) {
        setState(() {
          _totalDuration = duration.inSeconds;
        });
      }
    } catch (e) {
      debugPrint('Error loading audio: $e');
    }
  }

  void _updateCurrentSegment(int positionInSeconds) {
    final currentLesson = _playlist[_playlistIndex];
    final questions = currentLesson.lessonDetailListening.questionsListening;

    int newSegmentIndex = 0;

    if (questions.isNotEmpty) {
      // Map directly to questions since segments now match questions (using content)
      for (
        int i = 0;
        i < questions.length && i < _transcriptSegments.length;
        i++
      ) {
        final startTime = double.tryParse(questions[i].timeStart) ?? 0.0;
        final endTime = double.tryParse(questions[i].timeEnd) ?? 0.0;

        if (positionInSeconds >= startTime && positionInSeconds <= endTime) {
          newSegmentIndex = i;
          break;
        } else if (positionInSeconds > endTime && i == questions.length - 1) {
          newSegmentIndex = i;
        } else if (positionInSeconds < startTime) {
          newSegmentIndex = i > 0 ? i - 1 : 0;
          break;
        }
      }

      newSegmentIndex = newSegmentIndex.clamp(
        0,
        _transcriptSegments.length - 1,
      );
    } else {
      final rawIndex = (positionInSeconds / 3).floor();
      newSegmentIndex = (rawIndex - _segmentIntroOffset).clamp(
        0,
        _transcriptSegments.length - 1,
      );
    }

    if (newSegmentIndex != _currentSegmentIndex &&
        newSegmentIndex >= 0 &&
        newSegmentIndex < _transcriptSegments.length) {
      setState(() {
        _currentSegmentIndex = newSegmentIndex;
      });
      _scrollToSegment(newSegmentIndex);
    }
  }

  void _scrollToSegment(int index) {
    final key = _segmentKeys[index];
    if (key != null && key.currentContext != null) {
      Scrollable.ensureVisible(
        key.currentContext!,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
        alignment: 0.5,
      );
    }
  }

  Future<void> _playPause() async {
    if (_isPlaying) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.play();
    }
  }

  Future<void> _seekToPosition(double position) async {
    final seekTime = Duration(
      milliseconds: (position * _totalDuration * 1000).toInt(),
    );
    await _audioPlayer.seek(seekTime);
    setState(() {
      _currentProgress = position;
    });
  }

  Future<void> _seekToSegment(int index) async {
    if (index >= 0 && index < _transcriptSegments.length) {
      final currentLesson = _playlist[_playlistIndex];
      final questions = currentLesson.lessonDetailListening.questionsListening;

      Duration seekTime;

      if (questions.isNotEmpty && index < questions.length) {
        final startTime = double.tryParse(questions[index].timeStart) ?? 0.0;
        seekTime = Duration(milliseconds: (startTime * 1000).toInt());
      } else {
        seekTime = Duration(seconds: index * 3);
      }

      await _audioPlayer.seek(seekTime);
      setState(() {
        _currentSegmentIndex = index;
        _currentProgress = seekTime.inMilliseconds / (_totalDuration * 1000);
      });
    }
  }

  Future<void> _playSegment(int index) async {
    await _seekToSegment(index);
    if (!_isPlaying) {
      await _audioPlayer.play();
    }
  }

  Future<void> _prevSegment() async {
    final newIndex = (_currentSegmentIndex - 1).clamp(
      0,
      _transcriptSegments.length - 1,
    );
    await _seekToSegment(newIndex);
  }

  Future<void> _nextSegment() async {
    final newIndex = (_currentSegmentIndex + 1).clamp(
      0,
      _transcriptSegments.length - 1,
    );
    await _seekToSegment(newIndex);
  }

  Future<void> _prevLesson() async {
    if (_playlist.length <= 1) {
      Navigator.of(context).pop();
      return;
    }

    final prevIndex = (_playlistIndex - 1).clamp(0, _playlist.length - 1);
    if (prevIndex == _playlistIndex) return;
    _playlistIndex = prevIndex;
    await _loadLessonAtPlaylistIndex(_playlistIndex);
  }

  Future<void> _nextLesson() async {
    if (_playlist.length <= 1) {
      Navigator.of(context).pop();
      return;
    }

    final nextIndex = (_playlistIndex + 1).clamp(0, _playlist.length - 1);
    if (nextIndex == _playlistIndex) return;
    _playlistIndex = nextIndex;
    await _loadLessonAtPlaylistIndex(_playlistIndex);
  }

  Future<void> _loadLessonAtPlaylistIndex(int index) async {
    final lesson = _playlist[index];
    final questions = lesson.lessonDetailListening.questionsListening;
    await _audioPlayer.stop();

    setState(() {
      _currentProgress = 0.0;
      _currentSegmentIndex = 0;
      _hasAutoAdvanced = false;

      if (questions.isNotEmpty) {
        _transcriptSegments = questions.map((q) => q.content).toList();
      } else {
        _transcriptSegments = lesson.lessonDetailListening.fullTranscription;
      }

      _audioUrl = lesson.lessonDetailListening.fullAudioUrl;

      _segmentKeys.clear();
      _translations.clear(); // Clear translations when loading new lesson
      for (int i = 0; i < _transcriptSegments.length; i++) {
        _segmentKeys[i] = GlobalKey();
      }

      // Re-translate if translation is enabled
      if (_showTranslation && _selectedLanguage != null) {
        _translateSegments(_selectedLanguage!);
      }

      if (questions.isNotEmpty) {
        final lastQuestion = questions.last;
        _totalDuration =
            double.tryParse(lastQuestion.timeEnd)?.ceil() ??
            (_transcriptSegments.length * 3);
      } else {
        _totalDuration = _transcriptSegments.length * 3;
      }
    });
    await _setAudioSource();
    await _audioPlayer.play();
  }

  Future<void> _setPlaybackSpeed(double speed) async {
    _playbackSpeed = speed;
    await _audioPlayer.setSpeed(speed);
    setState(() {});
  }

  Future<void> _translateSegments(String targetLanguage) async {
    if (_isTranslating || _transcriptSegments.isEmpty) return;

    setState(() {
      _isTranslating = true;
    });

    try {
      // Translate all segments
      for (int i = 0; i < _transcriptSegments.length; i++) {
        if (mounted &&
            _showTranslation &&
            _selectedLanguage == targetLanguage) {
          final translatedText = await _translationService.translate(
            _transcriptSegments[i],
            targetLanguage,
          );
          if (mounted) {
            setState(() {
              _translations[i] = translatedText;
            });
          }
        }
      }
    } catch (e) {
      debugPrint('Error translating segments: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isTranslating = false;
        });
      }
    }
  }

  void _showSettingsBottomSheet() {
    ListenAndReadSettingsBottomSheet.show(
      context,
      selectedLanguage: _selectedLanguage,
      showTranslation: _showTranslation,
      onLanguageSelected: (language) async {
        setState(() {
          _selectedLanguage = language;
          _showTranslation = language != null;
        });

        // Save preferred language to local storage
        await _translationService.savePreferredLanguage(language);

        if (language != null) {
          _translateSegments(language);
        } else {
          _translations.clear();
        }
      },
      onTranslationToggled: (show) async {
        setState(() {
          _showTranslation = show;
          if (!show) {
            _selectedLanguage = null;
            _translations.clear();
          } else if (_selectedLanguage != null) {
            // Translate if language is already selected
            _translateSegments(_selectedLanguage!);
          }
        });

        // Save the change to local storage
        if (!show) {
          await _translationService.savePreferredLanguage(null);
        }
      },
      lessons: _playlist,
      currentLessonId: _playlist[_playlistIndex].id,
      onPlaylistChanged: (newList) async {
        final wasPlaying = _isPlaying;
        _playlist = List<LessonListeningPractice>.from(newList);
        _playlistIndex = 0;

        await _loadLessonAtPlaylistIndex(0);

        if (!wasPlaying) {
          await _audioPlayer.pause();
        }

        setState(() {});
      },
      onLessonSelected: (index) async {
        _playlistIndex = index;
        await _loadLessonAtPlaylistIndex(index);
        setState(() {});
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundSecondary,
      appBar: CustomAppBar(
        title: _playlist[_playlistIndex].title,
        backButtonText: 'Sessions',
        onBackTap: () => Navigator.of(context).pop(),
        customActions: [
          IconButton(
            onPressed: _showSettingsBottomSheet,
            icon: const Icon(Icons.settings),
          ),
        ],
        backgroundColor: AppColors.blueLight.withOpacity(0.2),
        foregroundColor: AppColors.black,
        titleColor: AppColors.black,
      ),
      body: Column(
        children: [
          Expanded(
            child: AudioTranscriptSection(
              segments: _transcriptSegments,
              translations: _translations,
              currentSegmentIndex: _currentSegmentIndex,
              selectedLanguage: _selectedLanguage,
              showTranslation: _showTranslation,
              isTranslating: _isTranslating,
              scrollController: _scrollController,
              segmentKeys: _segmentKeys,
              onSegmentTap: _seekToSegment,
              onPlaySegment: _playSegment,
            ),
          ),

          AudioPlayerControls(
            isPlaying: _isPlaying,
            currentProgress: _currentProgress,
            currentDuration: (_currentProgress * _totalDuration).toInt(),
            totalDuration: _totalDuration,
            playbackSpeed: _playbackSpeed,
            onPlayPause: _playPause,
            onSeekToPosition: _seekToPosition,
            onPrevSegment: _prevSegment,
            onNextSegment: _nextSegment,
            onPrevLesson: _prevLesson,
            onNextLesson: _nextLesson,
            onSpeedChanged: _setPlaybackSpeed,
          ),
        ],
      ),
    );
  }
}
