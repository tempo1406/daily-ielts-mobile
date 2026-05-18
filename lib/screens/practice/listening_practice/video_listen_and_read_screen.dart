import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:video_player/video_player.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:ielts_learning/models/listening_practice_model.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/custom_appbar.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/listen_and_read_settings_bottom_sheet.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/video_player_section.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/playlist_navigation_bar.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/transcript_section.dart';
import 'package:ielts_learning/core/services/translation_service.dart';
import 'package:ielts_learning/utils/func/video_utils.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class VideoListenAndReadScreen extends StatefulWidget {
  final LessonListeningPractice lesson;
  final List<LessonListeningPractice>? playlist;
  final int initialIndex;

  const VideoListenAndReadScreen({
    super.key,
    required this.lesson,
    this.playlist,
    this.initialIndex = 0,
  });

  @override
  State<VideoListenAndReadScreen> createState() => _VideoListenAndReadScreenState();
}

class _VideoListenAndReadScreenState extends State<VideoListenAndReadScreen> {
  VideoPlayerController? _videoController;
  YoutubePlayerController? _youtubeController;
  VideoType _videoType = VideoType.unknown;
  
  late List<LessonListeningPractice> _playlist;
  int _playlistIndex = 0;
  late List<String> _segments;
  late String _videoUrl;
  
  bool _isInitialized = false;
  bool _isPlaying = false;
  bool _isBuffering = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  int _currentSegmentIndex = 0;
  double _playbackSpeed = 1.0;
  
  String? _selectedLanguage;
  bool _showTranslation = false;
  
  final ScrollController _scrollController = ScrollController();
  final Map<int, GlobalKey> _segmentKeys = {};
  bool _hasAutoAdvanced = false;
  final TranslationService _translationService = GetIt.instance<TranslationService>();
  final Map<int, String> _translations = {}; // Cache translations by segment index

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _youtubeController?.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _initializeData() {
    _playlist = widget.playlist ?? [widget.lesson];
    _playlistIndex = widget.playlist != null 
        ? widget.initialIndex.clamp(0, _playlist.length - 1) 
        : 0;
    
    // Load preferred translation language
    _selectedLanguage = _translationService.getPreferredLanguage();
    _showTranslation = _selectedLanguage != null;
    
    _loadCurrentLesson();
  }

  Future<void> _loadCurrentLesson() async {
    final lesson = _playlist[_playlistIndex];
    final questions = lesson.lessonDetailListening.questionsListening;
    
    if (questions.isNotEmpty) {
      _segments = questions.map((q) => q.content).toList();
    } else {
      _segments = List<String>.from(lesson.lessonDetailListening.fullTranscription);
    }
    
    _videoUrl = lesson.lessonDetailListening.fullAudioUrl;
    
    _segmentKeys.clear();
    for (int i = 0; i < _segments.length; i++) {
      _segmentKeys[i] = GlobalKey();
    }
    
    setState(() {
      _currentSegmentIndex = 0;
      _position = Duration.zero;
      _isInitialized = false;
      _hasAutoAdvanced = false;
    });
    
    await _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    await _videoController?.dispose();
    _youtubeController?.dispose();
    
    _videoType = VideoUtils.getVideoType(_videoUrl);
    
    if (_videoType == VideoType.youtube) {
      await _initializeYouTubePlayer();
    } else if (_videoType == VideoType.direct) {
      await _initializeVideoPlayer();
    }
  }

  Future<void> _initializeYouTubePlayer() async {
    final videoId = VideoUtils.getYouTubeVideoId(_videoUrl);
    if (videoId == null) return;
    
    _youtubeController = YoutubePlayerController(
      initialVideoId: videoId,
      flags: const YoutubePlayerFlags(
        autoPlay: false,
        mute: false,
        disableDragSeek: false,
        loop: false,
        isLive: false,
        forceHD: false,
        enableCaption: true,
      ),
    );

    _youtubeController!.addListener(() {
      if (mounted) {
        final playerState = _youtubeController!.value.playerState;
        setState(() {
          _isPlaying = _youtubeController!.value.isPlaying;
          _position = _youtubeController!.value.position;
          _duration = _youtubeController!.value.metaData.duration;
          _isBuffering = playerState == PlayerState.buffering;
        });
        _updateCurrentSegment();
        
        if (playerState == PlayerState.ended && _playlist.length > 1 && !_hasAutoAdvanced) {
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

    setState(() {
      _isInitialized = true;
    });
  }

  Future<void> _initializeVideoPlayer() async {
    _videoController = VideoPlayerController.networkUrl(Uri.parse(_videoUrl));
    
    try {
      await _videoController!.initialize();
      
      _videoController!.addListener(() {
        if (mounted) {
          final controller = _videoController!;
          setState(() {
            _isPlaying = controller.value.isPlaying;
            _position = controller.value.position;
            _duration = controller.value.duration;
            _isBuffering = controller.value.isBuffering;
          });
          _updateCurrentSegment();
          
          final positionSeconds = controller.value.position.inSeconds;
          final durationSeconds = controller.value.duration.inSeconds;
          if (!controller.value.isPlaying &&
              durationSeconds > 0 &&
              positionSeconds >= durationSeconds - 1 &&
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

      setState(() {
        _isInitialized = true;
      });
    } catch (e) {
      debugPrint('Error initializing video: $e');
    }
  }

  void _updateCurrentSegment() {
    if (_segments.isEmpty || _duration.inSeconds == 0) return;
    
    final lesson = _playlist[_playlistIndex];
    final questions = lesson.lessonDetailListening.questionsListening;
    
    int newIndex = 0;
    
    if (questions.isNotEmpty) {
      for (int i = 0; i < questions.length && i < _segments.length; i++) {
        final startTime = double.tryParse(questions[i].timeStart) ?? 0.0;
        final endTime = double.tryParse(questions[i].timeEnd) ?? 0.0;
        
        if (_position.inSeconds >= startTime && _position.inSeconds <= endTime) {
          newIndex = i;
          break;
        }
      }
    } else {
      final segmentDuration = _duration.inSeconds / _segments.length;
      newIndex = (_position.inSeconds / segmentDuration).floor()
          .clamp(0, _segments.length - 1);
    }
    
    if (newIndex != _currentSegmentIndex) {
      setState(() {
        _currentSegmentIndex = newIndex;
      });
      _scrollToCurrentSegment();
    }
  }

  void _scrollToCurrentSegment() {
    final targetKey = _segmentKeys[_currentSegmentIndex];
    if (targetKey?.currentContext != null) {
      Scrollable.ensureVisible(
        targetKey!.currentContext!,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
        alignment: 0.3,
      );
    }
  }

  Future<void> _seekToSegment(int segmentIndex) async {
    if (segmentIndex < 0 || segmentIndex >= _segments.length) return;
    
    final lesson = _playlist[_playlistIndex];
    final questions = lesson.lessonDetailListening.questionsListening;
    
    Duration seekTime;
    
    if (questions.isNotEmpty && segmentIndex < questions.length) {
      final startTime = double.tryParse(questions[segmentIndex].timeStart) ?? 0.0;
      seekTime = Duration(milliseconds: (startTime * 1000).toInt());
    } else {
      final segmentDuration = _duration.inSeconds / _segments.length;
      seekTime = Duration(seconds: (segmentIndex * segmentDuration).round());
    }
    
    if (_videoType == VideoType.youtube && _youtubeController != null) {
      _youtubeController!.seekTo(seekTime);
    } else if (_videoController != null) {
      await _videoController!.seekTo(seekTime);
    }
    
    if (!_isPlaying) {
      _togglePlayPause();
    }
  }

  Future<void> _togglePlayPause() async {
    if (_videoType == VideoType.youtube && _youtubeController != null) {
      if (_isPlaying) {
        _youtubeController!.pause();
      } else {
        _youtubeController!.play();
      }
    } else if (_videoController != null) {
      if (_isPlaying) {
        await _videoController!.pause();
      } else {
        await _videoController!.play();
      }
    }
  }

  Future<void> _seekRelative(int seconds) async {
    final newPosition = Duration(
      seconds: (_position.inSeconds + seconds).clamp(0, _duration.inSeconds),
    );
    
    if (_videoType == VideoType.youtube && _youtubeController != null) {
      _youtubeController!.seekTo(newPosition);
    } else if (_videoController != null) {
      await _videoController!.seekTo(newPosition);
    }
  }

  Future<void> _changePlaybackSpeed(double speed) async {
    setState(() {
      _playbackSpeed = speed;
    });
    
    if (_videoType == VideoType.direct && _videoController != null) {
      await _videoController!.setPlaybackSpeed(speed);
    }
  }

  Future<void> _loadLessonAtPlaylistIndex(int index) async {
    if (index >= 0 && index < _playlist.length && index != _playlistIndex) {
      setState(() {
        _playlistIndex = index;
      });
      await _loadCurrentLesson();
    }
  }

  Future<void> _loadNextLessonAutomatically() async {
    if (_playlistIndex < _playlist.length - 1) {
      setState(() {
        _playlistIndex = _playlistIndex + 1;
      });
      await _loadCurrentLesson();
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
      },
      onTranslationToggled: (show) async {
        setState(() {
          _showTranslation = show;
          if (!show) {
            _selectedLanguage = null;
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
        _playlist = List<LessonListeningPractice>.from(newList);
        await _loadLessonAtPlaylistIndex(0);
      },
      onLessonSelected: (index) async {
        await _loadLessonAtPlaylistIndex(index);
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
          VideoPlayerSection(
            videoController: _videoController,
            youtubeController: _youtubeController,
            videoType: _videoType,
            isInitialized: _isInitialized,
            isPlaying: _isPlaying,
            isBuffering: _isBuffering,
            position: _position,
            duration: _duration,
            playbackSpeed: _playbackSpeed,
            title: _playlist[_playlistIndex].title,
            currentSegmentIndex: _currentSegmentIndex,
            totalSegments: _segments.length,
            onTogglePlayPause: _togglePlayPause,
            onSeekRelative: _seekRelative,
            onSeekToSegment: _seekToSegment,
            onChangePlaybackSpeed: _changePlaybackSpeed,
          ),
          
          if (_playlist.length > 1)
            PlaylistNavigationBar(
              currentIndex: _playlistIndex,
              totalItems: _playlist.length,
              currentTitle: _playlist[_playlistIndex].title,
              onPrevious: _playlistIndex > 0 
                  ? () => _loadLessonAtPlaylistIndex(_playlistIndex - 1)
                  : null,
              onNext: _playlistIndex < _playlist.length - 1
                  ? () => _loadLessonAtPlaylistIndex(_playlistIndex + 1)
                  : null,
            ),
          
          Expanded(
            child: TranscriptSection(
              segments: _segments,
              currentSegmentIndex: _currentSegmentIndex,
              selectedLanguage: _selectedLanguage,
              showTranslation: _showTranslation,
              scrollController: _scrollController,
              segmentKeys: _segmentKeys,
              onSegmentTap: _seekToSegment,
            ),
          ),
        ],
      ),
    );
  }
}
