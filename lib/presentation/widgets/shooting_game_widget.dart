import 'dart:math' as math;
import 'package:flutter/material.dart';

class ShootingGameWidget extends StatefulWidget {
  final int wordIndex;
  final int totalWords;
  final int animationTrigger;
  final bool isCorrect;

  const ShootingGameWidget({
    super.key,
    required this.wordIndex,
    required this.totalWords,
    required this.animationTrigger,
    this.isCorrect = true,
  });

  @override
  State<ShootingGameWidget> createState() => _ShootingGameWidgetState();
}

class _ShootingGameWidgetState extends State<ShootingGameWidget>
    with TickerProviderStateMixin {
  late AnimationController _shootController;
  late AnimationController _explosionController;
  late Animation<double> _shootAnimation;
  late Animation<double> _explosionAnimation;
  int _lastTrigger = 0;

  @override
  void initState() {
    super.initState();
    _shootController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _explosionController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _shootAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shootController, curve: Curves.easeOut),
    );
    _explosionAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _explosionController, curve: Curves.easeOut),
    );
  }

  @override
  void didUpdateWidget(ShootingGameWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animationTrigger != _lastTrigger) {
      _lastTrigger = widget.animationTrigger;
      _playShootAnimation();
    }
  }

  void _playShootAnimation() {
    _shootController.forward().then((_) {
      _shootController.reverse();
      _explosionController.forward().then((_) {
        _explosionController.reset();
      });
    });
  }

  @override
  void dispose() {
    _shootController.dispose();
    _explosionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = widget.totalWords > 0
        ? widget.wordIndex / widget.totalWords
        : 0.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final targetX = 50.0 + (constraints.maxWidth - 100) * progress;
        final targetY = 80.0;

        return Stack(
          children: [
            // Starfield background
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.indigo.shade900,
                    Colors.black,
                  ],
                ),
              ),
            ),
            // Stars
            CustomPaint(
              size: Size(constraints.maxWidth, constraints.maxHeight),
              painter: _StarPainter(),
            ),
            // Target
            AnimatedBuilder(
              animation: _shootAnimation,
              builder: (context, child) {
                final shootOffset = _shootAnimation.value * 20;
                return Positioned(
                  left: targetX - 30 - shootOffset,
                  top: targetY - 30,
                  child: child!,
                );
              },
              child: _TargetWidget(
                isHit: widget.isCorrect,
                explosionProgress: _explosionAnimation.value,
              ),
            ),
            // Gun/crosshair at bottom
            Positioned(
              bottom: 20,
              left: constraints.maxWidth / 2 - 25,
              child: AnimatedBuilder(
                animation: _shootAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: 1 + _shootAnimation.value * 0.2,
                    child: child,
                  );
                },
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade800,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: Center(
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Score indicator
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
                    const Icon(Icons.gps_fixed, color: Colors.red, size: 24),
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

class _TargetWidget extends StatelessWidget {
  final bool isHit;
  final double explosionProgress;

  const _TargetWidget({
    required this.isHit,
    required this.explosionProgress,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 60,
      height: 60,
      child: Stack(
        children: [
          // Target circles
          if (explosionProgress == 0)
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.red, width: 4),
              ),
              child: Center(
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.red, width: 3),
                  ),
                  child: Center(
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          // Explosion effect
          if (explosionProgress > 0)
            Opacity(
              opacity: 1 - explosionProgress,
              child: Transform.scale(
                scale: 1 + explosionProgress * 2,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Colors.orange,
                        Colors.red,
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  final math.Random _random = math.Random(42);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    for (var i = 0; i < 50; i++) {
      final x = _random.nextDouble() * size.width;
      final y = _random.nextDouble() * size.height;
      final radius = _random.nextDouble() * 2;
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
