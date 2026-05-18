import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class AudioPlayerControls extends StatelessWidget {
  final bool isPlaying;
  final double currentProgress;
  final int currentDuration;
  final int totalDuration;
  final double playbackSpeed;
  final VoidCallback onPlayPause;
  final Function(double) onSeekToPosition;
  final VoidCallback onPrevSegment;
  final VoidCallback onNextSegment;
  final VoidCallback onPrevLesson;
  final VoidCallback onNextLesson;
  final Function(double) onSpeedChanged;

  const AudioPlayerControls({
    super.key,
    required this.isPlaying,
    required this.currentProgress,
    required this.currentDuration,
    required this.totalDuration,
    required this.playbackSpeed,
    required this.onPlayPause,
    required this.onSeekToPosition,
    required this.onPrevSegment,
    required this.onNextSegment,
    required this.onPrevLesson,
    required this.onNextLesson,
    required this.onSpeedChanged,
  });

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Progress bar with time
          Row(
            children: [
              Text(
                _formatTime(currentDuration),
                style: AppStyle.labelSmall.copyWith(color: AppColors.textSecondary),
              ),
              Expanded(
                child: Slider(
                  value: currentProgress,
                  onChanged: onSeekToPosition,
                  activeColor: AppColors.blue,
                  inactiveColor: AppColors.border.withOpacity(0.3),
                ),
              ),
              Text(
                _formatTime(totalDuration),
                style: AppStyle.labelSmall.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
          
          const SizedBox(height: 10),
          
          // Playback speed selector
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.backgroundSecondary,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border.withOpacity(0.3)),
                ),
                child: DropdownButton<double>(
                  value: playbackSpeed,
                  underline: Container(),
                  isDense: true,
                  style: AppStyle.bodySmall.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                  items: [0.5, 0.75, 1.0, 1.25, 1.5, 2.0]
                      .map((speedValue) => DropdownMenuItem(
                            value: speedValue,
                            child: Text('${speedValue}x'),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      onSpeedChanged(value);
                    }
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Playback controls
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: onPrevLesson,
                icon: const Icon(Icons.skip_previous),
                iconSize: 24,
                color: AppColors.blue,
              ),
              const SizedBox(width: 4),

              IconButton(
                onPressed: onPrevSegment,
                icon: const Icon(Icons.skip_previous_outlined),
                iconSize: 24,
                color: AppColors.blue,
              ),

              const SizedBox(width: 8),

              GestureDetector(
                onTap: onPlayPause,
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.blue,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.blue.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    isPlaying ? Icons.pause : Icons.play_arrow,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ),

              const SizedBox(width: 8),

              IconButton(
                onPressed: onNextSegment,
                icon: const Icon(Icons.skip_next_outlined),
                iconSize: 24,
                color: AppColors.blue,
              ),
              const SizedBox(width: 4),

              IconButton(
                onPressed: onNextLesson,
                icon: const Icon(Icons.skip_next),
                iconSize: 24,
                color: AppColors.blue,
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

