import 'package:flutter/material.dart';

/// Animated scan-area overlay with darkened scrim and corner brackets.
class ScanOverlay extends StatefulWidget {
  const ScanOverlay({
    super.key,
    this.scanBoxSize = 290,
    this.animate = true,
  });

  final double scanBoxSize;
  final bool animate;

  @override
  State<ScanOverlay> createState() => _ScanOverlayState();
}

class _ScanOverlayState extends State<ScanOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    if (widget.animate) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant ScanOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.animate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _ScanOverlayPainter(
              scanBoxSize: widget.scanBoxSize,
              accentColor: accent,
              progress: _controller.value,
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _ScanOverlayPainter extends CustomPainter {
  _ScanOverlayPainter({
    required this.scanBoxSize,
    required this.accentColor,
    required this.progress,
  });

  final double scanBoxSize;
  final Color accentColor;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 - 44);
    final scanRect = Rect.fromCenter(
      center: center,
      width: scanBoxSize,
      height: scanBoxSize,
    );
    final rRect = RRect.fromRectAndRadius(scanRect, const Radius.circular(20));

    // Dark scrim outside the scan window
    final scrimPath = Path()
      ..addRect(Offset.zero & size)
      ..addRRect(rRect)
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(
      scrimPath,
      Paint()..color = Colors.black.withValues(alpha: 0.54),
    );

    // Subtle border
    canvas.drawRRect(
      rRect,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Corner brackets
    final bracketPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    const cornerLen = 28.0;
    const r = 20.0;

    // Top-left
    canvas.drawPath(
      Path()
        ..moveTo(scanRect.left, scanRect.top + cornerLen)
        ..lineTo(scanRect.left, scanRect.top + r)
        ..quadraticBezierTo(
          scanRect.left,
          scanRect.top,
          scanRect.left + r,
          scanRect.top,
        )
        ..lineTo(scanRect.left + cornerLen, scanRect.top),
      bracketPaint,
    );
    // Top-right
    canvas.drawPath(
      Path()
        ..moveTo(scanRect.right - cornerLen, scanRect.top)
        ..lineTo(scanRect.right - r, scanRect.top)
        ..quadraticBezierTo(
          scanRect.right,
          scanRect.top,
          scanRect.right,
          scanRect.top + r,
        )
        ..lineTo(scanRect.right, scanRect.top + cornerLen),
      bracketPaint,
    );
    // Bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(scanRect.left, scanRect.bottom - cornerLen)
        ..lineTo(scanRect.left, scanRect.bottom - r)
        ..quadraticBezierTo(
          scanRect.left,
          scanRect.bottom,
          scanRect.left + r,
          scanRect.bottom,
        )
        ..lineTo(scanRect.left + cornerLen, scanRect.bottom),
      bracketPaint,
    );
    // Bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(scanRect.right - cornerLen, scanRect.bottom)
        ..lineTo(scanRect.right - r, scanRect.bottom)
        ..quadraticBezierTo(
          scanRect.right,
          scanRect.bottom,
          scanRect.right,
          scanRect.bottom - r,
        )
        ..lineTo(scanRect.right, scanRect.bottom - cornerLen),
      bracketPaint,
    );

    // Animated horizontal laser line
    final lineY = scanRect.top + 16 + (scanBoxSize - 32) * progress;
    final linePaint = Paint()
      ..shader = LinearGradient(
        colors: [
          accentColor.withValues(alpha: 0.0),
          accentColor.withValues(alpha: 0.9),
          accentColor.withValues(alpha: 0.0),
        ],
      ).createShader(
        Rect.fromLTWH(scanRect.left + 12, lineY - 1, scanBoxSize - 24, 2),
      )
      ..strokeWidth = 2.5;
    canvas.drawLine(
      Offset(scanRect.left + 14, lineY),
      Offset(scanRect.right - 14, lineY),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ScanOverlayPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.scanBoxSize != scanBoxSize;
  }
}
