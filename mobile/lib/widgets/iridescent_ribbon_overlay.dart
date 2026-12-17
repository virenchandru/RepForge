import 'package:flutter/material.dart';

class IridescentRibbonOverlay extends StatelessWidget {
  const IridescentRibbonOverlay({super.key, this.opacity = 0.62});

  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _IridescentRibbonPainter(opacity: opacity),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _IridescentRibbonPainter extends CustomPainter {
  const _IridescentRibbonPainter({required this.opacity});

  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final bounds = Offset.zero & size;
    final ribbonPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xBFE99ACF),
          Color(0xC6B9A8F5),
          Color(0xB848CBE5),
          Color(0xBFE99ACF),
        ],
        stops: [0, 0.36, 0.7, 1],
      ).createShader(bounds);

    final paths = [
      Path()
        ..moveTo(size.width * 0.2, -size.height * 0.18)
        ..cubicTo(
          size.width * 0.23,
          size.height * 0.35,
          size.width * 0.82,
          size.height * 0.5,
          size.width * 0.68,
          size.height * 1.18,
        ),
      Path()
        ..moveTo(size.width * 0.56, -size.height * 0.22)
        ..cubicTo(
          size.width * 0.48,
          size.height * 0.26,
          size.width * 1.04,
          size.height * 0.52,
          size.width * 0.82,
          size.height * 1.16,
        ),
      Path()
        ..moveTo(-size.width * 0.12, size.height * 0.7)
        ..cubicTo(
          size.width * 0.22,
          size.height * 0.22,
          size.width * 0.62,
          size.height * 0.25,
          size.width * 0.91,
          size.height * 0.02,
        ),
    ];

    for (final (index, path) in paths.indexed) {
      final scale = index == 2 ? 0.68 : 1.0;
      ribbonPaint
        ..strokeWidth = size.height * (index == 2 ? 0.18 : 0.3)
        ..colorFilter = ColorFilter.mode(
          Colors.white.withValues(alpha: opacity * scale),
          BlendMode.modulate,
        );
      canvas.drawPath(path, ribbonPaint);

      final edgePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = size.height * 0.012
        ..color = Colors.white.withValues(alpha: opacity * 0.8 * scale)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5);
      canvas.drawPath(path, edgePaint);
    }
  }

  @override
  bool shouldRepaint(_IridescentRibbonPainter oldDelegate) =>
      opacity != oldDelegate.opacity;
}
