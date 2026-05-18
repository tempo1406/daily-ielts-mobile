import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:just_audio/just_audio.dart';

class SectionAudioPlayer extends StatefulWidget {
  final int section;
  final String? audioUrl;
  final int? testDuration; // in minutes

  const SectionAudioPlayer({
    super.key,
    required this.section,
    this.audioUrl,
    this.testDuration,
  });

  @override
  State<SectionAudioPlayer> createState() => _SectionAudioPlayerState();
}

class _SectionAudioPlayerState extends State<SectionAudioPlayer> {
  late AudioPlayer _audioPlayer;
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _initializeAudio();
  }

  @override
  void didUpdateWidget(SectionAudioPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reinitialize audio if the section or audioUrl changed
    if (oldWidget.section != widget.section ||
        oldWidget.audioUrl != widget.audioUrl) {
      _audioPlayer.stop(); // Stop current audio
      _initializeAudio(); // Load new audio
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  void _initializeAudio() async {
    // Reset state
    setState(() {
      _isPlaying = false;
      _position = Duration.zero;
      _duration = Duration.zero;
    });

    if (widget.audioUrl == null || widget.audioUrl!.isEmpty) {
      // Set default duration if no audio
      if (widget.testDuration != null) {
        setState(() {
          _duration = Duration(minutes: widget.testDuration!);
        });
      }
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await _audioPlayer.setUrl(widget.audioUrl!);
      print('Audio loaded for section ${widget.section}: ${widget.audioUrl}');

      // Listen to player state changes
      _audioPlayer.playingStream.listen((playing) {
        if (mounted) {
          setState(() {
            _isPlaying = playing;
          });
        }
      });

      _audioPlayer.durationStream.listen((duration) {
        if (mounted && duration != null) {
          setState(() {
            _duration = duration;
          });
        }
      });

      _audioPlayer.positionStream.listen((position) {
        if (mounted) {
          setState(() {
            _position = position;
          });
        }
      });
    } catch (e) {
      print('Error loading audio for section ${widget.section}: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _toggleAudio() async {
    if (widget.audioUrl == null || widget.audioUrl!.isEmpty) {
      return;
    }

    try {
      if (_isPlaying) {
        await _audioPlayer.pause();
        print('Paused section ${widget.section}');
      } else {
        await _audioPlayer.play();
        print('Playing section ${widget.section}');
      }
    } catch (e) {
      print('Error toggling audio for section ${widget.section}: $e');
    }
  }

  void _onSeek(Duration position) async {
    if (widget.audioUrl == null || widget.audioUrl!.isEmpty) {
      return;
    }

    try {
      await _audioPlayer.seek(position);
      print('Seeked to ${position.inSeconds}s in section ${widget.section}');
    } catch (e) {
      print('Error seeking audio for section ${widget.section}: $e');
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.blueLight.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.headphones, color: AppColors.blueLight, size: 20),
              const SizedBox(width: 8),
              Text(
                'Section ${widget.section} Audio',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              const Spacer(),
              if (_isLoading)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Text(
                  '${_formatDuration(_position)} / ${_formatDuration(_duration)}',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Progress bar
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
              activeTrackColor: AppColors.blueLight,
              inactiveTrackColor: Colors.grey[300],
              thumbColor: AppColors.blueLight,
            ),
            child: Slider(
              value:
                  _duration.inMilliseconds > 0
                      ? _position.inMilliseconds / _duration.inMilliseconds
                      : 0.0,
              onChanged:
                  widget.audioUrl != null && widget.audioUrl!.isNotEmpty
                      ? (value) {
                        final newPosition = Duration(
                          milliseconds:
                              (value * _duration.inMilliseconds).round(),
                        );
                        _onSeek(newPosition);
                      }
                      : null,
            ),
          ),

          const SizedBox(height: 8),

          // Play controls
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: _isLoading ? null : _toggleAudio,
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _isLoading ? Colors.grey[400] : AppColors.blueLight,
                    shape: BoxShape.circle,
                  ),
                  child:
                      _isLoading
                          ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                          : Icon(
                            _isPlaying ? Icons.pause : Icons.play_arrow,
                            color: Colors.white,
                            size: 24,
                          ),
                ),
              ),
            ],
          ),

          // Show message if no audio
          if (widget.audioUrl == null || widget.audioUrl!.isEmpty)
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.orange[700], size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'No audio available for this section',
                    style: TextStyle(color: Colors.orange[700], fontSize: 12),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
