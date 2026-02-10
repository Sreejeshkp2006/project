import 'package:flutter/material.dart';
import 'dart:async';

class EnergEyeLogo extends StatefulWidget {
  final double size;
  final Color? color;

  const EnergEyeLogo({
    super.key,
    this.size = 100,
    this.color,
  });

  @override
  State<EnergEyeLogo> createState() => _EnergEyeLogoState();
}

class _EnergEyeLogoState extends State<EnergEyeLogo> with SingleTickerProviderStateMixin {
  late AnimationController _blinkController;
  Timer? _blinkTimer;

  @override
  void initState() {
    super.initState();
    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );

    // Initial delay before first blink
    _scheduleNextBlink();
  }

  void _scheduleNextBlink() {
    _blinkTimer?.cancel();
    _blinkTimer = Timer(const Duration(seconds: 4), () async {
      if (mounted) {
        await _blinkController.forward();
        await _blinkController.reverse();
        _scheduleNextBlink();
      }
    });
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _blinkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _blinkController,
      builder: (context, child) {
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: CustomPaint(
            painter: _EnergEyePainter(
              color: widget.color ?? Colors.greenAccent.shade700,
              blinkValue: _blinkController.value,
            ),
          ),
        );
      },
    );
  }
}

class _EnergEyePainter extends CustomPainter {
  final Color color;
  final double blinkValue;

  _EnergEyePainter({
    required this.color,
    required this.blinkValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Calculate vertical squash for blinking
    // When blinkValue is 1.0, the eye is closed (height effectively 0)
    final double squash = 1.0 - (blinkValue * 0.95);
    final double eyeHeight = h * squash;
    final double verticalOffset = (h - eyeHeight) / 2;

    // 1. Draw Eye Shape (Outer)
    final Path eyePath = Path();
    eyePath.moveTo(0, h / 2);
    // Squash the bezier control points towards the horizontal center line
    eyePath.quadraticBezierTo(w / 2, h / 2 - (h * 0.75 * squash), w, h / 2);
    eyePath.quadraticBezierTo(w / 2, h / 2 + (h * 0.75 * squash), 0, h / 2);
    eyePath.close();

    final Paint eyePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: 0.1),
          color.withValues(alpha: 0.4),
        ],
      ).createShader(Rect.fromLTWH(0, verticalOffset, w, eyeHeight))
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.05;

    canvas.drawPath(eyePath, eyePaint);

    // If the eye is too "closed", don't draw the pupil/bolt to avoid glitches
    if (squash > 0.1) {
      // 2. Draw Pupil (Circle)
      final double pupilRadius = (w * 0.25) * squash;
      canvas.drawCircle(
        Offset(w / 2, h / 2),
        pupilRadius,
        Paint()..color = color.withValues(alpha: 0.2 * squash),
      );

      // 3. Draw Bolt (The Energy pupil)
      final Path boltPath = Path();
      final double centerX = w / 2;
      final double centerY = h / 2;
      final double bw = w * 0.2; // bolt width
      final double bh = (h * 0.4) * squash; // bolted height squash

      boltPath.moveTo(centerX + bw * 0.2, centerY - bh / 2);
      boltPath.lineTo(centerX - bw * 0.5, centerY + bh * 0.05);
      boltPath.lineTo(centerX, centerY + bh * 0.05);
      boltPath.lineTo(centerX - bw * 0.2, centerY + bh / 2);
      boltPath.lineTo(centerX + bw * 0.5, centerY - bh * 0.05);
      boltPath.lineTo(centerX, centerY - bh * 0.05);
      boltPath.close();

      final Paint boltPaint = Paint()
        ..color = color.withValues(alpha: squash)
        ..style = PaintingStyle.fill
        ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 2);

      canvas.drawPath(boltPath, boltPaint);

      // 4. Add small reflections
      final Paint reflectionPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.3 * squash)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        Offset(centerX + pupilRadius * 0.4, centerY - pupilRadius * 0.4),
        pupilRadius * 0.2,
        reflectionPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EnergEyePainter oldDelegate) => 
      oldDelegate.blinkValue != blinkValue || oldDelegate.color != color;
}
