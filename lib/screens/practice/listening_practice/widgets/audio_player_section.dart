import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class AudioPlayerSection extends StatelessWidget {
  final bool isPlaying;
  final double playbackSpeed;
  final double currentPosition;
  final double duration;
  final VoidCallback onPlayPause;
  final ValueChanged<double> onSpeedChanged;
  final ValueChanged<double> onSeek;

  const AudioPlayerSection({
    super.key,
    required this.isPlaying,
    required this.playbackSpeed,
    required this.currentPosition,
    required this.duration,
    required this.onPlayPause,
    required this.onSpeedChanged,
    required this.onSeek,
  });

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final progress = duration > 0 ? currentPosition / duration : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Play button and speed selector
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: Icon(
                  isPlaying
                      ? Icons.pause_circle_filled
                      : Icons.play_circle_filled,
                ),
                iconSize: 48,
                color: Theme.of(context).primaryColor,
                onPressed: onPlayPause,
              ),
              const SizedBox(width: 16),
              _SpeedSelector(
                speed: playbackSpeed,
                onSpeedChanged: onSpeedChanged,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Progress bar
          _AudioProgressBar(
            progress: progress,
            currentPosition: currentPosition,
            duration: duration,
            onSeek: onSeek,
            formatDuration: _formatDuration,
          ),
        ],
      ),
    );
  }
}

class _SpeedSelector extends StatelessWidget {
  final double speed;
  final ValueChanged<double> onSpeedChanged;

  const _SpeedSelector({required this.speed, required this.onSpeedChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Speed', style: TextStyle(fontSize: 12, color: Colors.grey)),
        DropdownButton<double>(
          value: speed,
          dropdownColor: AppColors.background,
          underline: Container(),
          items:
              [0.5, 0.75, 1.0, 1.25, 1.5, 2.0]
                  .map(
                    (speedValue) => DropdownMenuItem(
                      value: speedValue,
                      child: Text(
                        '${speedValue}x',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  )
                  .toList(),
          onChanged: (value) {
            if (value != null) {
              onSpeedChanged(value);
            }
          },
        ),
      ],
    );
  }
}

class _AudioProgressBar extends StatelessWidget {
  final double progress;
  final double currentPosition;
  final double duration;
  final ValueChanged<double> onSeek;
  final String Function(Duration) formatDuration;

  const _AudioProgressBar({
    required this.progress,
    required this.currentPosition,
    required this.duration,
    required this.onSeek,
    required this.formatDuration,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
          ),
          child: Slider(
            value: progress.clamp(0.0, 1.0),
            onChanged: onSeek,
            activeColor: Theme.of(context).primaryColor,
            inactiveColor: Colors.grey.shade300,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                formatDuration(
                  Duration(milliseconds: (currentPosition * 1000).toInt()),
                ),
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
              Text(
                formatDuration(
                  Duration(milliseconds: (duration * 1000).toInt()),
                ),
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
