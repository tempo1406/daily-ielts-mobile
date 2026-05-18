import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ielts_learning/utils/gens/assets.gen.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';
import 'package:ielts_learning/screens/home/bloc/streak/streak_bloc.dart';

class StreakDialog extends StatefulWidget {
  final VoidCallback? onCheckInSuccess;

  const StreakDialog({super.key, this.onCheckInSuccess});

  @override
  State<StreakDialog> createState() => _StreakDialogState();

  static Future<bool?> show(
    BuildContext context, {
    VoidCallback? onCheckInSuccess,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (context) => StreakDialog(onCheckInSuccess: onCheckInSuccess),
    );
  }
}

class _StreakDialogState extends State<StreakDialog> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<StreakBloc, StreakState>(
      listener: (context, state) {
        if (state.checkInResponse != null) {
          final checkIn = state.checkInResponse!;

          // Play confetti on successful check-in
          _confettiController.play();

          // Notify parent that check-in succeeded
          widget.onCheckInSuccess?.call();

          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(checkIn.message)));
        }

        if (state.failure != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.failure!.message)));
        }
      },
      child: BlocBuilder<StreakBloc, StreakState>(
        builder: (context, state) {
          return _buildDialog(context, state);
        },
      ),
    );
  }

  Widget _buildDialog(BuildContext context, StreakState state) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 80),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 65),
            padding: const EdgeInsets.all(28),
            constraints: const BoxConstraints(maxWidth: 400),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFF5F3FF), Color(0xFFFFFFFF)],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 70),
                Text(
                  '${state.streakResponse?.currentStreak ?? 0} Day Streak!',
                  style: AppStyle.headingLarge.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 28,
                  ),
                ).animate().fadeIn(duration: 600.ms).scale(delay: 200.ms),
                const SizedBox(height: 12),
                Text(
                  state.streakResponse?.canCheckIn == false
                      ? 'You already checked in today.'
                      : 'Check in today to continue your streak!',
                  textAlign: TextAlign.center,
                  style: AppStyle.bodyRegular.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 15,
                  ),
                ).animate().fadeIn(delay: 300.ms),
                const SizedBox(height: 36),
                _buildWeekCalendar(state),
                const SizedBox(height: 36),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed:
                        state.isCheckingIn ||
                                (state.streakResponse?.canCheckIn == false)
                            ? null
                            : () {
                              context.read<StreakBloc>().add(
                                const StreakEvent.checkIn(),
                              );
                            },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.textPrimary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child:
                        state.isCheckingIn
                            ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                            : Text(
                              state.streakResponse?.canCheckIn == false
                                  ? 'Checked in'
                                  : 'Check-in',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                  ),
                ).animate().slideY(begin: 0.3, delay: 600.ms),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(false);
                  },
                  child: Text(
                    'Not now',
                    style: AppStyle.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ).animate().fadeIn(delay: 700.ms),
              ],
            ),
          ),
          Positioned(
            top: 0,
            child: Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors:
                          (state.streakResponse?.canCheckIn ?? true)
                              ? [
                                const Color(0xFFE0E0E0),
                                const Color(0xFFBDBDBD),
                              ]
                              : [
                                const Color(0xFFE8DEFF),
                                const Color(0xFFD4C5F9),
                              ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color:
                            (state.streakResponse?.canCheckIn ?? true)
                                ? Colors.grey.withValues(alpha: 0.2)
                                : AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Center(
                    child:
                        (state.streakResponse?.canCheckIn ?? true)
                            ? Assets.icons.fireUnactive.svg(
                              width: 75,
                              height: 75,
                            )
                            : Assets.icons.fire.svg(width: 75, height: 75),
                  ),
                )
                .animate()
                .scale(duration: 600.ms, curve: Curves.elasticOut)
                .then()
                .shimmer(
                  duration: 1500.ms,
                  color: Colors.white.withValues(alpha: 0.5),
                ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: pi / 2,
              blastDirectionality: BlastDirectionality.explosive,
              emissionFrequency: 0.05,
              numberOfParticles: 20,
              gravity: 0.3,
              shouldLoop: false,
              colors: const [
                Color(0xFFFFB86C),
                Color(0xFFFF6B2D),
                Color(0xFFFFC107),
                Color(0xFFE8DEFF),
                Color(0xFFD4C5F9),
                AppColors.primary,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekCalendar(StreakState state) {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final weekProgress = _calculateWeekProgress(state);
    final isLoadingData = state.streakResponse == null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(7, (index) {
          final isCompleted = weekProgress[index];
          return Flexible(
            child: _buildDayItem(
              days[index],
              isCompleted,
              index,
              isLoadingData,
            ),
          );
        }),
      ),
    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2, delay: 400.ms);
  }

  Widget _buildDayItem(
    String day,
    bool isCompleted,
    int index, [
    bool isLoading = false,
  ]) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          day,
          style: AppStyle.bodySmall.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 8),
        Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:
                    isCompleted
                        ? AppColors.orange.withValues(alpha: 0.1)
                        : AppColors.border.withValues(alpha: 0.2),
              ),
              child: Center(
                child:
                    isLoading
                        ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.textSecondary.withValues(alpha: 0.5),
                            ),
                          ),
                        )
                        : isCompleted
                        ? Assets.icons.fire.svg(width: 22, height: 22)
                        : Assets.icons.fireUnactive.svg(width: 22, height: 22),
              ),
            )
            .animate(delay: Duration(milliseconds: 500 + (index * 100)))
            .scale(begin: const Offset(0, 0), curve: Curves.elasticOut),
      ],
    );
  }

  List<bool> _calculateWeekProgress(StreakState state) {
    if (state.streakResponse == null) {
      return List.filled(7, false);
    }

    final now = DateTime.now();
    final currentWeekday = now.weekday;
    final currentStreak = state.streakResponse!.currentStreak;
    final lastCheckInDate = state.streakResponse!.lastCheckInDate;

    List<bool> weekProgress = List.filled(7, false);

    if (lastCheckInDate != null) {
      final checkInDate = lastCheckInDate;
      final today = DateTime(now.year, now.month, now.day);
      final checkInDay = DateTime(
        checkInDate.year,
        checkInDate.month,
        checkInDate.day,
      );

      final isCheckedInToday = checkInDay.isAtSameMomentAs(today);

      if (isCheckedInToday && currentStreak > 0) {
        int streakDaysInThisWeek = currentStreak;
        if (streakDaysInThisWeek > currentWeekday) {
          streakDaysInThisWeek = currentWeekday;
        }

        for (int i = 0; i < streakDaysInThisWeek; i++) {
          final dayIndex = currentWeekday - 1 - i;
          if (dayIndex >= 0) {
            weekProgress[dayIndex] = true;
          }
        }
      }
    }

    return weekProgress;
  }
}
