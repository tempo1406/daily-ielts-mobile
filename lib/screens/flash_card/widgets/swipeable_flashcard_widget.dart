import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ielts_learning/core/di/injection.dart';
import 'package:ielts_learning/core/services/audio/pronunciation_service.dart';
import 'package:ielts_learning/models/enums/vocabulary_type.dart';
import 'package:ielts_learning/models/vocabulary_model.dart';
import 'package:ielts_learning/screens/flash_card/bloc/flashcard_bloc.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class SwipeableFlashcardWidget extends StatefulWidget {
  final List<VocabularyModel> vocabularies;
  final int currentIndex;
  final Function(int index) onIndexChanged;
  final Function(VocabularyModel vocabulary) onTap;

  const SwipeableFlashcardWidget({
    super.key,
    required this.vocabularies,
    required this.currentIndex,
    required this.onIndexChanged,
    required this.onTap,
  });

  @override
  State<SwipeableFlashcardWidget> createState() =>
      _SwipeableFlashcardWidgetState();
}

class _SwipeableFlashcardWidgetState extends State<SwipeableFlashcardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  Offset _dragOffset = Offset.zero;
  bool _isDragging = false;
  bool _isFront = true;
  final PronunciationService _pronunciationService =
      getIt<PronunciationService>();
  bool _isPlayingAudio = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    _pronunciationService.stop();
    super.dispose();
  }

  void _flip() {
    if (_controller.isAnimating) return;

    if (_isFront) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
    _isFront = !_isFront;
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta;
      _isDragging = true;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    final screenWidth = MediaQuery.of(context).size.width;

    if (_dragOffset.dx.abs() > screenWidth * 0.3) {
      // Swipe threshold reached
      if (_dragOffset.dx > 0) {
        // Swipe right - previous card
        _animateSwipe(screenWidth);
        Future.delayed(const Duration(milliseconds: 200), () {
          if (widget.currentIndex > 0) {
            widget.onIndexChanged(widget.currentIndex - 1);
            _resetCard();
          } else {
            _resetCard();
          }
        });
      } else {
        // Swipe left - next card
        _animateSwipe(-screenWidth);
        Future.delayed(const Duration(milliseconds: 200), () {
          if (widget.currentIndex < widget.vocabularies.length - 1) {
            widget.onIndexChanged(widget.currentIndex + 1);
            _resetCard();
          } else {
            _resetCard();
          }
        });
      }
    } else {
      _resetCard();
    }
  }

  void _animateSwipe(double targetX) {
    setState(() {
      _dragOffset = Offset(targetX, _dragOffset.dy);
    });
  }

  void _resetCard() {
    setState(() {
      _dragOffset = Offset.zero;
      _isDragging = false;
      _isFront = true;
    });
    _controller.reset();
  }

  void _goToNext() {
    if (widget.currentIndex < widget.vocabularies.length - 1) {
      _animateSwipe(-MediaQuery.of(context).size.width);
      Future.delayed(const Duration(milliseconds: 200), () {
        widget.onIndexChanged(widget.currentIndex + 1);
        _resetCard();
      });
    }
  }

  void _goToPrevious() {
    if (widget.currentIndex > 0) {
      _animateSwipe(MediaQuery.of(context).size.width);
      Future.delayed(const Duration(milliseconds: 200), () {
        widget.onIndexChanged(widget.currentIndex - 1);
        _resetCard();
      });
    }
  }

  Future<void> _playPronunciation(String word) async {
    setState(() => _isPlayingAudio = true);

    await _pronunciationService.play(
      text: word,
      lang: 'en',
      onComplete: () {
        if (mounted) setState(() => _isPlayingAudio = false);
      },
      onError: (error) {
        if (mounted) {
          setState(() => _isPlayingAudio = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Cannot play pronunciation: $error'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
    );
  }

  void _toggleStarStatus() {
    final vocabulary = widget.vocabularies[widget.currentIndex];
    final newStatus =
        vocabulary.isLearned
            ? VocabularyStatusEnum.learning
            : VocabularyStatusEnum.learned;

    context.read<FlashcardBloc>().add(
      FlashcardEvent.updateVocabularyStatus(vocabulary.id, newStatus),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          newStatus == VocabularyStatusEnum.learned
              ? 'Marked as Learned! ⭐'
              : 'Marked as Learning 📚',
        ),
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.vocabularies.isEmpty) {
      return const SizedBox();
    }

    final vocabulary = widget.vocabularies[widget.currentIndex];
    final screenWidth = MediaQuery.of(context).size.width;
    final rotation = _dragOffset.dx / screenWidth * 0.3;
    final opacity = (1 - (_dragOffset.dx.abs() / screenWidth)).clamp(0.0, 1.0);

    return Column(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: _flip,
            onPanUpdate: _onPanUpdate,
            onPanEnd: _onPanEnd,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Next card preview
                if (widget.currentIndex < widget.vocabularies.length - 1)
                  Transform.scale(
                    scale: 0.9,
                    child: Opacity(
                      opacity: 0.5,
                      child: _buildCard(
                        widget.vocabularies[widget.currentIndex + 1],
                        isInteractive: false,
                      ),
                    ),
                  ),

                // Current card
                Transform.translate(
                  offset: _dragOffset,
                  child: Transform.rotate(
                    angle: rotation,
                    child: Opacity(
                      opacity: opacity,
                      child: AnimatedBuilder(
                        animation: _animation,
                        builder: (context, child) {
                          final angle = _animation.value * pi;
                          final transform =
                              Matrix4.identity()
                                ..setEntry(3, 2, 0.001)
                                ..rotateY(angle);

                          return Transform(
                            transform: transform,
                            alignment: Alignment.center,
                            child:
                                angle >= pi / 2
                                    ? Transform(
                                      transform:
                                          Matrix4.identity()..rotateY(pi),
                                      alignment: Alignment.center,
                                      child: _buildBack(vocabulary),
                                    )
                                    : _buildFront(vocabulary),
                          );
                        },
                      ),
                    ),
                  ),
                ),

                // Swipe indicators
                if (_isDragging && _dragOffset.dx.abs() > 20)
                  Positioned(
                    top: 40,
                    child: _SwipeIndicator(
                      direction: _dragOffset.dx > 0 ? 'PREVIOUS' : 'NEXT',
                      color: _dragOffset.dx > 0 ? Colors.blue : Colors.green,
                    ),
                  ),
              ],
            ),
          ),
        ),

        // Bottom control buttons
        const SizedBox(height: 20),
        _buildControlButtons(),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildControlButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Previous button
          _ControlButton(
            icon: Icons.arrow_back_rounded,
            label: 'Previous',
            color: Colors.blue,
            isEnabled: widget.currentIndex > 0,
            onTap: _goToPrevious,
          ),

          // Flip button
          _ControlButton(
            icon: Icons.flip_rounded,
            label: 'Flip',
            color: AppColors.primary,
            isEnabled: true,
            onTap: _flip,
            isLarge: true,
          ),

          // Next button
          _ControlButton(
            icon: Icons.arrow_forward_rounded,
            label: 'Next',
            color: Colors.green,
            isEnabled: widget.currentIndex < widget.vocabularies.length - 1,
            onTap: _goToNext,
          ),
        ],
      ),
    );
  }

  Widget _buildCard(VocabularyModel vocabulary, {bool isInteractive = true}) {
    return _buildFront(vocabulary);
  }

  Widget _buildFront(VocabularyModel vocabulary) {
    return GestureDetector(
      onLongPress: () => widget.onTap(vocabulary),
      child: Container(
        width: double.infinity,
        height: 400,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary,
              AppColors.primary.withAlpha((0.8 * 255).toInt()),
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withAlpha((0.4 * 255).toInt()),
              blurRadius: 30,
              offset: const Offset(0, 15),
            ),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Star button (top right)
            Positioned(
              top: -20,
              right: -20,
              child: GestureDetector(
                onTap: _toggleStarStatus,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha((0.2 * 255).toInt()),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    vocabulary.isLearned ? Icons.star : Icons.star_border,
                    color:
                        vocabulary.isLearned
                            ? Colors.amber
                            : Colors.white.withAlpha((0.7 * 255).toInt()),
                    size: 24,
                  ),
                ),
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    vocabulary.keyword.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  if (vocabulary.details.pronunciation != null)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          vocabulary.details.pronunciation!,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w400,
                            color: Colors.white.withAlpha((0.9 * 255).toInt()),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(width: 12),
                        GestureDetector(
                          onTap: () => _playPronunciation(vocabulary.keyword),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(
                                (0.2 * 255).toInt(),
                              ),
                              shape: BoxShape.circle,
                            ),
                            child:
                                _isPlayingAudio
                                    ? SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation(
                                          Colors.white,
                                        ),
                                      ),
                                    )
                                    : Icon(
                                      Icons.volume_up_rounded,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha((0.25 * 255).toInt()),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Text(
                      vocabulary.details.type?.toUpperCase() ?? 'WORD',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white.withAlpha((0.95 * 255).toInt()),
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'TAP TO FLIP • SWIPE TO NAVIGATE',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withAlpha((0.7 * 255).toInt()),
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBack(VocabularyModel vocabulary) {
    return GestureDetector(
      onLongPress: () => widget.onTap(vocabulary),
      child: Container(
        width: double.infinity,
        height: 400,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha((0.15 * 255).toInt()),
              blurRadius: 30,
              offset: const Offset(0, 15),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (vocabulary.details.meaning != null) ...[
              Text(
                vocabulary.details.meaning!,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
            ],
            if (vocabulary.details.example != null) ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha((0.1 * 255).toInt()),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.format_quote,
                          size: 18,
                          color: AppColors.primary.withAlpha(
                            (0.6 * 255).toInt(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Example',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary.withAlpha(
                              (0.8 * 255).toInt(),
                            ),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      vocabulary.details.example!,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textPrimary.withAlpha(
                          (0.8 * 255).toInt(),
                        ),
                        height: 1.6,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
            const Spacer(),
            Text(
              'TAP TO FLIP • LONG PRESS FOR DETAILS',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary.withAlpha((0.6 * 255).toInt()),
                letterSpacing: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _SwipeIndicator extends StatelessWidget {
  final String direction;
  final Color color;

  const _SwipeIndicator({required this.direction, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: color.withAlpha((0.4 * 255).toInt()),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (direction == 'PREVIOUS')
            const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 18),
          if (direction == 'PREVIOUS') const SizedBox(width: 8),
          Text(
            direction,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: 1.2,
            ),
          ),
          if (direction == 'NEXT') const SizedBox(width: 8),
          if (direction == 'NEXT')
            const Icon(
              Icons.arrow_forward_rounded,
              color: Colors.white,
              size: 18,
            ),
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isEnabled;
  final VoidCallback onTap;
  final bool isLarge;

  const _ControlButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.isEnabled,
    required this.onTap,
    this.isLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.all(isLarge ? 20 : 16),
        decoration: BoxDecoration(
          color: isEnabled ? color : AppColors.textSecondary.withAlpha(50),
          shape: BoxShape.circle,
          boxShadow:
              isEnabled
                  ? [
                    BoxShadow(
                      color: color.withAlpha((0.3 * 255).toInt()),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ]
                  : [],
        ),
        child: Icon(icon, color: Colors.white, size: isLarge ? 32 : 24),
      ),
    );
  }
}
