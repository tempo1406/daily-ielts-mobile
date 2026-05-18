import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:ielts_learning/utils/func/video_utils.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class SimpleVideoPlayer extends StatefulWidget {
  final String videoUrl;
  final double startTime;
  final double endTime;
  final double currentAudioPosition;
  final bool isAudioPlaying;
  final double playbackSpeed;

  const SimpleVideoPlayer({
    super.key,
    required this.videoUrl,
    required this.startTime,
    required this.endTime,
    required this.currentAudioPosition,
    required this.isAudioPlaying,
    this.playbackSpeed = 1.0,
  });

  @override
  State<SimpleVideoPlayer> createState() => _SimpleVideoPlayerState();
}

class _SimpleVideoPlayerState extends State<SimpleVideoPlayer> {
  VideoPlayerController? _videoController;
  YoutubePlayerController? _youtubeController;
  VideoType _videoType = VideoType.unknown;
  bool _isInitialized = false;
  bool _isDisposed = false;
  
  DateTime? _lastSeekAt;
  static const _minSeekInterval = Duration(milliseconds: 700);
  static const _driftThresholdSeconds = 0.75;
  static const double _epsilonSeconds = 0.15;

  bool _wasAudioPlaying = false;
  bool _wasInRange = false;
  DateTime? _initialAlignAt;
  double? _prevAudioPos;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  @override
  void didUpdateWidget(SimpleVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUrl != widget.videoUrl) {
      _disposePlayer();
      _initializePlayer();
      return;
    }

    final questionChanged = oldWidget.startTime != widget.startTime || oldWidget.endTime != widget.endTime;
    if (_isInitialized && questionChanged) {
      final startDur = Duration(milliseconds: (widget.startTime * 1000).toInt());
      if (_videoType == VideoType.youtube && _youtubeController != null) {
        _youtubeController!.seekTo(startDur);
      } else if (_videoController != null) {
        _videoController!.seekTo(startDur);
      }
      final now = DateTime.now();
      _lastSeekAt = now;
      _initialAlignAt = now;
      _wasInRange = false;

      final audioPos = widget.currentAudioPosition;
      final inRange = audioPos >= widget.startTime && audioPos <= widget.endTime;
      if (!widget.isAudioPlaying || !inRange) {
        if (_videoType == VideoType.youtube && _youtubeController != null) {
          _youtubeController!.pause();
        } else if (_videoController != null) {
          _videoController!.pause();
        }
      }
      return;
    }
    if (_isInitialized) {
      _syncVideoWithAudio();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _disposePlayer();
    super.dispose();
  }

  Future<void> _initializePlayer() async {
    if (widget.videoUrl.isEmpty) return;

    _videoType = VideoUtils.getVideoType(widget.videoUrl);
    
    if (_videoType == VideoType.youtube) {
      await _initializeYouTubePlayer();
    } else if (_videoType == VideoType.direct) {
      await _initializeVideoPlayer();
    }
  }

  Future<void> _initializeYouTubePlayer() async {
    final videoId = VideoUtils.getYouTubeVideoId(widget.videoUrl);
    if (videoId == null || _isDisposed) return;
    
    _youtubeController = YoutubePlayerController(
      initialVideoId: videoId,
      flags: const YoutubePlayerFlags(
        autoPlay: false,
        mute: true,
        disableDragSeek: true,
        loop: false,
        isLive: false,
        hideControls: true,
        enableCaption: false,
      ),
    );

    if (!_isDisposed) {
      setState(() {
        _isInitialized = true;
      });
      
      _syncVideoWithAudio();
    }
  }

  Future<void> _initializeVideoPlayer() async {
    if (_isDisposed) return;

    _videoController = VideoPlayerController.networkUrl(
      Uri.parse(widget.videoUrl),
      videoPlayerOptions: VideoPlayerOptions(
        mixWithOthers: true,
      ),
    );
    
    try {
      await _videoController!.initialize();
      await _videoController!.setVolume(0.0);
      
      if (!_isDisposed) {
        setState(() {
          _isInitialized = true;
        });
        
        _syncVideoWithAudio();
      }
    } catch (e) {
      debugPrint('Error initializing video player: $e');
    }
  }

  void _disposePlayer() {
    _videoController?.dispose();
    _youtubeController?.dispose();
    _videoController = null;
    _youtubeController = null;
    _isInitialized = false;
    
  }

  void _syncVideoWithAudio() {
    if (_isDisposed || !_isInitialized) return;

    final audioPosition = widget.currentAudioPosition;
    
    final inRange = audioPosition >= widget.startTime && audioPosition <= widget.endTime;
    if (!inRange) {
      final shouldSnapToStart = audioPosition < (widget.startTime - _epsilonSeconds);
      if (shouldSnapToStart) {
        final startDur = Duration(milliseconds: (widget.startTime * 1000).toInt());
        if (_videoType == VideoType.youtube && _youtubeController != null) {
          _youtubeController!.seekTo(startDur);
        } else if (_videoController != null) {
          _videoController!.seekTo(startDur);
        }
        _lastSeekAt = DateTime.now();
        _initialAlignAt = _lastSeekAt;
      }
      if (_videoType == VideoType.youtube && _youtubeController != null) {
        if (_youtubeController!.value.isPlaying) {
          _youtubeController!.pause();
        }
      } else if (_videoController != null && _videoController!.value.isPlaying) {
        _videoController!.pause();
      }
      _initialAlignAt = null;
      _wasInRange = false;
      _wasAudioPlaying = widget.isAudioPlaying;
      _prevAudioPos = audioPosition;
      return;
    }

    final wrappedToStart = _prevAudioPos != null &&
        (_prevAudioPos! > (widget.endTime - _epsilonSeconds)) &&
        (audioPosition <= (widget.startTime + _epsilonSeconds));
    if (wrappedToStart) {
      final startDur = Duration(milliseconds: (widget.startTime * 1000).toInt());
      if (_videoType == VideoType.youtube && _youtubeController != null) {
        _youtubeController!.seekTo(startDur);
      } else if (_videoController != null) {
        _videoController!.seekTo(startDur);
      }
      final now = DateTime.now();
      _lastSeekAt = now;
      _initialAlignAt = now;
    }

    final desiredPos = Duration(milliseconds: (audioPosition * 1000).toInt());

    Duration currentVideoPos = Duration.zero;
    if (_videoType == VideoType.youtube && _youtubeController != null) {
      currentVideoPos = _youtubeController!.value.position;
    } else if (_videoController != null) {
      currentVideoPos = _videoController!.value.position;
    }

  final deltaMs = desiredPos.inMilliseconds - currentVideoPos.inMilliseconds;
    final now = DateTime.now();
    final canSeekNow = _lastSeekAt == null || now.difference(_lastSeekAt!) > _minSeekInterval;

    final enteringAndPlaying = inRange && widget.isAudioPlaying && (!_wasInRange || !_wasAudioPlaying);
    if (enteringAndPlaying && canSeekNow) {
      if (_videoType == VideoType.youtube && _youtubeController != null) {
        _youtubeController!.seekTo(desiredPos);
      } else if (_videoController != null) {
        _videoController!.seekTo(desiredPos);
      }
      _lastSeekAt = now;
      _initialAlignAt = now;
    }

    final enoughTimeSinceInitial = _initialAlignAt == null || now.difference(_initialAlignAt!) > const Duration(milliseconds: 900);
    if (enoughTimeSinceInitial && deltaMs > (_driftThresholdSeconds * 1000) && canSeekNow) {
      if (_videoType == VideoType.youtube && _youtubeController != null) {
        _youtubeController!.seekTo(desiredPos);
      } else if (_videoController != null) {
        _videoController!.seekTo(desiredPos);
      }
      _lastSeekAt = now;
    }

    if (_videoType == VideoType.youtube && _youtubeController != null) {
      if (widget.isAudioPlaying && !_youtubeController!.value.isPlaying) {
        _youtubeController!.play();
      } else if (!widget.isAudioPlaying && _youtubeController!.value.isPlaying) {
        _youtubeController!.pause();
      }
      try {
        if (_youtubeController!.value.playbackRate != widget.playbackSpeed) {
          _youtubeController!.setPlaybackRate(widget.playbackSpeed);
        }
      } catch (_) {}
    } else if (_videoController != null) {
      if (widget.isAudioPlaying && !_videoController!.value.isPlaying) {
        _videoController!.play();
      } else if (!widget.isAudioPlaying && _videoController!.value.isPlaying) {
        _videoController!.pause();
      }
      
      if (_videoController!.value.playbackSpeed != widget.playbackSpeed) {
        _videoController!.setPlaybackSpeed(widget.playbackSpeed);
      }
    }

    _wasInRange = inRange;
    _wasAudioPlaying = widget.isAudioPlaying;
    _prevAudioPos = audioPosition;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.videoUrl.isEmpty) {
      return const SizedBox.shrink();
    }

    if (!_isInitialized) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.black12,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: _buildVideoPlayer(),
        ),
      ),
    );
  }

  Widget _buildVideoPlayer() {
    if (_videoType == VideoType.youtube && _youtubeController != null) {
      return YoutubePlayer(
        controller: _youtubeController!,
        showVideoProgressIndicator: false,
        progressIndicatorColor: AppColors.blue,
        bottomActions: const [],
      );
    } else if (_videoType == VideoType.direct && _videoController != null) {
      return VideoPlayer(_videoController!);
    } else {
      return Container(
        color: Colors.black87,
        child: const Center(
          child: Icon(
            Icons.videocam_off,
            color: Colors.white54,
            size: 48,
          ),
        ),
      );
    }
  }
}
