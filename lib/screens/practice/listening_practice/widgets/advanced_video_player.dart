import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:ielts_learning/utils/func/video_utils.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class AdvancedVideoPlayer extends StatefulWidget {
  final String videoUrl;
  final VoidCallback? onVideoEnded;
  final ValueChanged<Duration>? onProgressChanged;
  final bool autoPlay;
  final bool showControls;

  const AdvancedVideoPlayer({
    super.key,
    required this.videoUrl,
    this.onVideoEnded,
    this.onProgressChanged,
    this.autoPlay = false,
    this.showControls = true,
  });

  @override
  State<AdvancedVideoPlayer> createState() => _AdvancedVideoPlayerState();
}

class _AdvancedVideoPlayerState extends State<AdvancedVideoPlayer> {
  VideoPlayerController? _videoController;
  YoutubePlayerController? _youtubeController;
  VideoType _videoType = VideoType.unknown;
  bool _isInitialized = false;
  bool _isPlaying = false;
  bool _showControls = true;
  double _playbackSpeed = 1.0;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _isBuffering = false;

  final List<double> _playbackSpeeds = [0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0];

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    _videoType = VideoUtils.getVideoType(widget.videoUrl);
    
    if (_videoType == VideoType.youtube) {
      await _initializeYouTubePlayer();
    } else if (_videoType == VideoType.direct) {
      await _initializeVideoPlayer();
    }
  }

  Future<void> _initializeYouTubePlayer() async {
    final videoId = VideoUtils.getYouTubeVideoId(widget.videoUrl);
    if (videoId != null) {
      _youtubeController = YoutubePlayerController(
        initialVideoId: videoId,
        flags: YoutubePlayerFlags(
          autoPlay: widget.autoPlay,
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
          setState(() {
            _isPlaying = _youtubeController!.value.isPlaying;
            _position = _youtubeController!.value.position;
            _duration = _youtubeController!.value.metaData.duration;
            // YouTube player doesn't expose isBuffering, use playerState instead
            _isBuffering = _youtubeController!.value.playerState == PlayerState.buffering;
          });
          
          widget.onProgressChanged?.call(_position);
          
          if (_youtubeController!.value.playerState == PlayerState.ended) {
            widget.onVideoEnded?.call();
          }
        }
      });

      setState(() {
        _isInitialized = true;
      });
    }
  }

  Future<void> _initializeVideoPlayer() async {
    _videoController = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
    
    await _videoController!.initialize();
    
    _videoController!.addListener(() {
      if (mounted) {
        setState(() {
          _isPlaying = _videoController!.value.isPlaying;
          _position = _videoController!.value.position;
          _duration = _videoController!.value.duration;
          _isBuffering = _videoController!.value.isBuffering;
        });
        
        widget.onProgressChanged?.call(_position);
        
        if (_videoController!.value.position >= _videoController!.value.duration) {
          widget.onVideoEnded?.call();
        }
      }
    });

    if (widget.autoPlay) {
      await _videoController!.play();
    }

    setState(() {
      _isInitialized = true;
    });
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _youtubeController?.dispose();
    super.dispose();
  }

  Future<void> _togglePlayPause() async {
    if (_videoType == VideoType.youtube && _youtubeController != null) {
      if (_isPlaying) {
        _youtubeController!.pause();
      } else {
        _youtubeController!.play();
      }
    } else if (_videoType == VideoType.direct && _videoController != null) {
      if (_isPlaying) {
        await _videoController!.pause();
      } else {
        await _videoController!.play();
      }
    }
  }

  Future<void> _seekTo(Duration position) async {
    if (_videoType == VideoType.youtube && _youtubeController != null) {
      _youtubeController!.seekTo(position);
    } else if (_videoType == VideoType.direct && _videoController != null) {
      await _videoController!.seekTo(position);
    }
  }

  Future<void> _changePlaybackSpeed(double speed) async {
    setState(() {
      _playbackSpeed = speed;
    });
    
    if (_videoType == VideoType.direct && _videoController != null) {
      await _videoController!.setPlaybackSpeed(speed);
    }
    // Note: YouTube player handles speed internally
  }

  Future<void> _skipSeconds(int seconds) async {
    final newPosition = _position + Duration(seconds: seconds);
    final clampedPosition = newPosition < Duration.zero 
        ? Duration.zero 
        : (newPosition > _duration ? _duration : newPosition);
    await _seekTo(clampedPosition);
  }

  void _toggleControlsVisibility() {
    setState(() {
      _showControls = !_showControls;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Container(
        height: 200,
        color: Colors.black,
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    return GestureDetector(
      onTap: widget.showControls ? _toggleControlsVisibility : null,
      child: Container(
        height: 200,
        color: Colors.black,
        child: Stack(
          children: [
            // Video Player
            Positioned.fill(
              child: _buildVideoPlayer(),
            ),
            
            // Loading indicator
            if (_isBuffering)
              const Positioned.fill(
                child: Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              ),
            
            // Controls overlay
            if (widget.showControls && _showControls)
              Positioned.fill(
                child: _buildControlsOverlay(),
              ),
          ],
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
        progressColors: ProgressBarColors(
          playedColor: AppColors.blue,
          handleColor: AppColors.blue,
        ),
      );
    } else if (_videoType == VideoType.direct && _videoController != null) {
      return AspectRatio(
        aspectRatio: _videoController!.value.aspectRatio,
        child: VideoPlayer(_videoController!),
      );
    }
    
    return const Center(
      child: Text(
        'Unsupported video format',
        style: TextStyle(color: Colors.white),
      ),
    );
  }

  Widget _buildControlsOverlay() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withOpacity(0.3),
            Colors.transparent,
            Colors.transparent,
            Colors.black.withOpacity(0.7),
          ],
          stops: const [0, 0.3, 0.7, 1],
        ),
      ),
      child: Column(
        children: [
          // Top controls (if needed)
          const Spacer(),
          
          // Center play/pause button
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: () => _skipSeconds(-10),
                  icon: const Icon(Icons.replay_10, color: Colors.white, size: 32),
                ),
                const SizedBox(width: 20),
                IconButton(
                  onPressed: _togglePlayPause,
                  icon: Icon(
                    _isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                    color: Colors.white,
                    size: 50,
                  ),
                ),
                const SizedBox(width: 20),
                IconButton(
                  onPressed: () => _skipSeconds(10),
                  icon: const Icon(Icons.forward_10, color: Colors.white, size: 32),
                ),
              ],
            ),
          ),
          
          const Spacer(),
          
          // Bottom controls
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Progress bar
                Row(
                  children: [
                    Text(
                      _formatTime(_position),
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor: AppColors.blue,
                          inactiveTrackColor: Colors.white.withOpacity(0.3),
                          thumbColor: AppColors.blue,
                          overlayColor: AppColors.blue.withOpacity(0.2),
                          trackHeight: 3,
                          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                        ),
                        child: Slider(
                          value: _duration.inMilliseconds > 0
                              ? _position.inMilliseconds / _duration.inMilliseconds
                              : 0,
                          onChanged: (value) {
                            final newPosition = Duration(
                              milliseconds: (value * _duration.inMilliseconds).round(),
                            );
                            _seekTo(newPosition);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _formatTime(_duration),
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ],
                ),
                
                const SizedBox(height: 8),
                
                // Control buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Speed control
                    PopupMenuButton<double>(
                      icon: const Icon(Icons.speed, color: Colors.white),
                      onSelected: _changePlaybackSpeed,
                      itemBuilder: (context) => _playbackSpeeds
                          .map((speed) => PopupMenuItem(
                                value: speed,
                                child: Row(
                                  children: [
                                    Text('${speed}x'),
                                    if (speed == _playbackSpeed)
                                      const Icon(Icons.check, size: 16),
                                  ],
                                ),
                              ))
                          .toList(),
                    ),
                    
                    // Fullscreen (placeholder)
                    IconButton(
                      onPressed: () {
                        // TODO: Implement fullscreen
                      },
                      icon: const Icon(Icons.fullscreen, color: Colors.white),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;
    
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
  }
}