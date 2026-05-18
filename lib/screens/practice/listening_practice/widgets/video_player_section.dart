import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:ielts_learning/utils/func/video_utils.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class VideoPlayerSection extends StatefulWidget {
  final VideoPlayerController? videoController;
  final YoutubePlayerController? youtubeController;
  final VideoType videoType;
  final bool isInitialized;
  final bool isPlaying;
  final bool isBuffering;
  final Duration position;
  final Duration duration;
  final double playbackSpeed;
  final String title;
  final int currentSegmentIndex;
  final int totalSegments;
  final VoidCallback onTogglePlayPause;
  final Function(int) onSeekRelative;
  final Function(int) onSeekToSegment;
  final Function(double) onChangePlaybackSpeed;

  const VideoPlayerSection({
    super.key,
    this.videoController,
    this.youtubeController,
    required this.videoType,
    required this.isInitialized,
    required this.isPlaying,
    required this.isBuffering,
    required this.position,
    required this.duration,
    required this.playbackSpeed,
    required this.title,
    required this.currentSegmentIndex,
    required this.totalSegments,
    required this.onTogglePlayPause,
    required this.onSeekRelative,
    required this.onSeekToSegment,
    required this.onChangePlaybackSpeed,
  });

  @override
  State<VideoPlayerSection> createState() => _VideoPlayerSectionState();
}

class _VideoPlayerSectionState extends State<VideoPlayerSection> {
  bool _showControls = true;
  Timer? _hideControlsTimer;

  @override
  void dispose() {
    _hideControlsTimer?.cancel();
    super.dispose();
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
    
    if (_showControls && widget.isPlaying) {
      _startHideControlsTimer();
    }
  }

  void _startHideControlsTimer() {
    _hideControlsTimer?.cancel();
    _hideControlsTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && widget.isPlaying) {
        setState(() {
          _showControls = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 250,
      color: Colors.black,
      child: !widget.isInitialized
          ? const Center(
              child: CircularProgressIndicator(color: Colors.white),
            )
          : GestureDetector(
              onTap: _toggleControls,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: _buildVideoPlayer(),
                  ),
                  
                  if (widget.isBuffering)
                    const Positioned.fill(
                      child: Center(
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 3,
                        ),
                      ),
                    ),
                  
                  if (_showControls)
                    Positioned.fill(
                      child: _VideoControlsOverlay(
                        title: widget.title,
                        isPlaying: widget.isPlaying,
                        position: widget.position,
                        duration: widget.duration,
                        playbackSpeed: widget.playbackSpeed,
                        currentSegmentIndex: widget.currentSegmentIndex,
                        totalSegments: widget.totalSegments,
                        videoType: widget.videoType,
                        videoController: widget.videoController,
                        youtubeController: widget.youtubeController,
                        onTogglePlayPause: () {
                          widget.onTogglePlayPause();
                          if (widget.isPlaying) {
                            _startHideControlsTimer();
                          }
                        },
                        onSeekRelative: (seconds) {
                          widget.onSeekRelative(seconds);
                          _startHideControlsTimer();
                        },
                        onSeekToSegment: (index) {
                          widget.onSeekToSegment(index);
                          _startHideControlsTimer();
                        },
                        onChangePlaybackSpeed: (speed) {
                          widget.onChangePlaybackSpeed(speed);
                          _startHideControlsTimer();
                        },
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildVideoPlayer() {
    if (widget.videoType == VideoType.youtube && widget.youtubeController != null) {
      return YoutubePlayer(
        controller: widget.youtubeController!,
        showVideoProgressIndicator: false,
        progressIndicatorColor: AppColors.blue,
        progressColors: ProgressBarColors(
          playedColor: AppColors.blue,
          handleColor: AppColors.blue,
        ),
      );
    } else if (widget.videoType == VideoType.direct && widget.videoController != null) {
      return Center(
        child: AspectRatio(
          aspectRatio: widget.videoController!.value.aspectRatio,
          child: VideoPlayer(widget.videoController!),
        ),
      );
    }
    
    return const Center(
      child: Text(
        'Unsupported video format',
        style: TextStyle(color: Colors.white),
      ),
    );
  }
}

class _VideoControlsOverlay extends StatelessWidget {
  final String title;
  final bool isPlaying;
  final Duration position;
  final Duration duration;
  final double playbackSpeed;
  final int currentSegmentIndex;
  final int totalSegments;
  final VideoType videoType;
  final VideoPlayerController? videoController;
  final YoutubePlayerController? youtubeController;
  final VoidCallback onTogglePlayPause;
  final Function(int) onSeekRelative;
  final Function(int) onSeekToSegment;
  final Function(double) onChangePlaybackSpeed;

  const _VideoControlsOverlay({
    required this.title,
    required this.isPlaying,
    required this.position,
    required this.duration,
    required this.playbackSpeed,
    required this.currentSegmentIndex,
    required this.totalSegments,
    required this.videoType,
    this.videoController,
    this.youtubeController,
    required this.onTogglePlayPause,
    required this.onSeekRelative,
    required this.onSeekToSegment,
    required this.onChangePlaybackSpeed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withOpacity(0.6),
            Colors.transparent,
            Colors.transparent,
            Colors.black.withOpacity(0.8),
          ],
          stops: const [0, 0.2, 0.6, 1],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const Spacer(),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildCenterControlButton(
                icon: Icons.replay_10,
                onPressed: () => onSeekRelative(-10),
              ),
              
              const SizedBox(width: 40),
              
              GestureDetector(
                onTap: onTogglePlayPause,
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isPlaying ? Icons.pause : Icons.play_arrow,
                    color: Colors.black,
                    size: 36,
                  ),
                ),
              ),
              
              const SizedBox(width: 40),
              
              _buildCenterControlButton(
                icon: Icons.forward_10,
                onPressed: () => onSeekRelative(10),
              ),
            ],
          ),
          
          const Spacer(),
          
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Text(
                        _formatTime(position),
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: Colors.red,
                            inactiveTrackColor: Colors.white.withOpacity(0.3),
                            thumbColor: Colors.red,
                            overlayColor: Colors.red.withOpacity(0.2),
                            trackHeight: 3,
                            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                          ),
                          child: Slider(
                            value: duration.inMilliseconds > 0
                                ? position.inMilliseconds / duration.inMilliseconds
                                : 0,
                            onChanged: (value) {
                              final newPosition = Duration(
                                milliseconds: (value * duration.inMilliseconds).round(),
                              );
                              if (videoType == VideoType.youtube && youtubeController != null) {
                                youtubeController!.seekTo(newPosition);
                              } else if (videoController != null) {
                                videoController!.seekTo(newPosition);
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _formatTime(duration),
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 8),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildControlButton(
                            icon: Icons.skip_previous,
                            onPressed: currentSegmentIndex > 0
                                ? () => onSeekToSegment(currentSegmentIndex - 1)
                                : null,
                          ),
                          
                          _buildControlButton(
                            icon: Icons.skip_next,
                            onPressed: currentSegmentIndex < totalSegments - 1
                                ? () => onSeekToSegment(currentSegmentIndex + 1)
                                : null,
                          ),
                        ],
                      ),
                      
                      PopupMenuButton<double>(
                        icon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.speed, color: Colors.white, size: 20),
                            const SizedBox(width: 4),
                            Text(
                              '${playbackSpeed}x',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        onSelected: onChangePlaybackSpeed,
                        itemBuilder: (context) => [
                          const PopupMenuItem(value: 0.25, child: Text('0.25x')),
                          const PopupMenuItem(value: 0.5, child: Text('0.5x')),
                          const PopupMenuItem(value: 0.75, child: Text('0.75x')),
                          const PopupMenuItem(value: 1.0, child: Text('Normal')),
                          const PopupMenuItem(value: 1.25, child: Text('1.25x')),
                          const PopupMenuItem(value: 1.5, child: Text('1.5x')),
                          const PopupMenuItem(value: 1.75, child: Text('1.75x')),
                          const PopupMenuItem(value: 2.0, child: Text('2.0x')),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCenterControlButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.6),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 28,
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon, color: Colors.white, size: 24),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(
        minWidth: 40,
        minHeight: 40,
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

