import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

/// Draggable Dictionary Bubble Widget
class DraggableDictionaryBubble extends StatefulWidget {
  final int vocabCount;
  final VoidCallback onTap;

  const DraggableDictionaryBubble({
    super.key,
    required this.vocabCount,
    required this.onTap,
  });

  @override
  State<DraggableDictionaryBubble> createState() =>
      _DraggableDictionaryBubbleState();
}

class _DraggableDictionaryBubbleState extends State<DraggableDictionaryBubble> {
  Offset _position = const Offset(300, 500); // Default position
  bool _isDragging = false;
  final double _bubbleSize = 60.0;

  @override
  void initState() {
    super.initState();
    // Update position after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final size = MediaQuery.of(context).size;
      setState(() {
        _position = Offset(
          size.width - _bubbleSize - 20,
          size.height - _bubbleSize - 100,
        );
      });
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _position = Offset(
        _position.dx + details.delta.dx,
        _position.dy + details.delta.dy,
      );
    });
  }

  void _onPanEnd(DragEndDetails details) {
    // Snap to nearest edge
    final size = MediaQuery.of(context).size;
    final centerX = size.width / 2;

    setState(() {
      _isDragging = false;

      // Snap to left or right edge
      if (_position.dx < centerX) {
        // Snap to left
        _position = Offset(20, _position.dy);
      } else {
        // Snap to right
        _position = Offset(size.width - _bubbleSize - 20, _position.dy);
      }

      // Keep within vertical bounds
      if (_position.dy < 100) {
        _position = Offset(_position.dx, 100);
      } else if (_position.dy > size.height - _bubbleSize - 100) {
        _position = Offset(_position.dx, size.height - _bubbleSize - 100);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedPositioned(
      duration: _isDragging ? Duration.zero : const Duration(milliseconds: 300),
      curve: Curves.easeOutBack,
      left: _position.dx,
      top: _position.dy,
      child: GestureDetector(
        onTap: widget.onTap,
        onPanStart: (_) => setState(() => _isDragging = true),
        onPanUpdate: _onPanUpdate,
        onPanEnd: _onPanEnd,
        child: AnimatedScale(
          scale: _isDragging ? 1.1 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: AnimatedOpacity(
            opacity: _isDragging ? 0.8 : 1.0,
            duration: const Duration(milliseconds: 200),
            child: Container(
              width: _bubbleSize,
              height: _bubbleSize,
              decoration: BoxDecoration(
                color: AppColors.orange,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Book icon
                  const Center(
                    child: Icon(Icons.book, color: Colors.white, size: 28),
                  ),
                  // Badge counter
                  if (widget.vocabCount > 0)
                    Positioned(
                      right: 2,
                      top: 2,
                      child: Container(
                        constraints: const BoxConstraints(
                          minWidth: 20,
                          minHeight: 20,
                        ),
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: FittedBox(
                          fit: BoxFit.contain,
                          child: Text(
                            widget.vocabCount > 99
                                ? '99+'
                                : '${widget.vocabCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.none,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
