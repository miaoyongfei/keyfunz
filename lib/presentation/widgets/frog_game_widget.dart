import 'package:flutter/material.dart';

class FrogGameWidget extends StatefulWidget {
  final int wordIndex;
  final int totalWords;
  final int animationTrigger;
  final bool isCorrect;

  const FrogGameWidget({
    super.key,
    required this.wordIndex,
    required this.totalWords,
    required this.animationTrigger,
    this.isCorrect = true,
  });

  @override
  State<FrogGameWidget> createState() => _FrogGameWidgetState();
}

class _FrogGameWidgetState extends State<FrogGameWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _jumpAnimation;
  int _lastTrigger = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _jumpAnimation = Tween<double>(begin: 0, end: -50).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void didUpdateWidget(FrogGameWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animationTrigger != _lastTrigger && widget.isCorrect) {
      _lastTrigger = widget.animationTrigger;
      _playJumpAnimation();
    }
  }

  void _playJumpAnimation() {
    _controller.forward().then((_) {
      _controller.reverse();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = widget.totalWords > 0
        ? widget.wordIndex / widget.totalWords
        : 0.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final riverWidth = constraints.maxWidth;
        final frogStartX = 50.0;
        final frogEndX = riverWidth - 100;
        final frogY = constraints.maxHeight - 80;
        final frogX = frogStartX + (frogEndX - frogStartX) * progress;

        return Stack(
          children: [
            // River background
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.blue.shade300,
                    Colors.blue.shade600,
                  ],
                ),
              ),
            ),
            // Lily pads (stepping stones)
            ...List.generate(5, (index) {
              final x = frogStartX + (frogEndX - frogStartX) * (index / 4);
              return Positioned(
                left: x - 20,
                top: frogY + 20,
                child: Container(
                  width: 40,
                  height: 15,
                  decoration: BoxDecoration(
                    color: Colors.green.shade400,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              );
            }),
            // Water ripples
            Positioned.fill(
              child: CustomPaint(
                painter: _RipplePainter(),
              ),
            ),
            // Frog
            AnimatedBuilder(
              animation: _jumpAnimation,
              builder: (context, child) {
                return Positioned(
                  left: frogX - 25,
                  top: frogY + _jumpAnimation.value,
                  child: child!,
                );
              },
              child: _FrogWidget(isHappy: widget.isCorrect),
            ),
            // Progress indicator on the other side
            Positioned(
              right: 20,
              top: 20,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.flag, color: Colors.white, size: 24),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.wordIndex}/${widget.totalWords}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _FrogWidget extends StatelessWidget {
  final bool isHappy;

  const _FrogWidget({required this.isHappy});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: Colors.green,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.green.shade700, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Eyes
          Positioned(
            top: 8,
            left: 10,
            child: Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Container(
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(
                    color: Colors.black,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 8,
            right: 10,
            child: Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Container(
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(
                    color: Colors.black,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
          // Mouth
          Positioned(
            bottom: 10,
            left: 15,
            right: 15,
            child: Container(
              height: isHappy ? 8 : 4,
              decoration: BoxDecoration(
                color: Colors.green.shade700,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(isHappy ? 20 : 4),
                  topRight: Radius.circular(isHappy ? 20 : 4),
                  bottomLeft: Radius.circular(isHappy ? 0 : 4),
                  bottomRight: Radius.circular(isHappy ? 0 : 4),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RipplePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (var i = 0; i < 5; i++) {
      final y = size.height * (0.2 + i * 0.15);
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
