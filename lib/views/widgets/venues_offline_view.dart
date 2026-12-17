import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Full-area offline state: disconnected Wi-Fi illustration, message and a
/// dark pill `Retry` button.
class VenuesOfflineView extends StatelessWidget {
  final VoidCallback onRetry;

  const VenuesOfflineView({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 96),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 220,
              height: 220,
              child: Image.asset(
                'assets/images/venues_offline.jpg',
                fit: BoxFit.contain,
                cacheWidth: 660,
                // Multiply blends the photo's white backdrop into the canvas.
                color: AppColors.scaffold,
                colorBlendMode: BlendMode.multiply,
                errorBuilder: (_, _, _) =>
                    const CustomPaint(painter: _OfflineWifiPainter()),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Could not load venues',
              style: AppText.sheetTitle.copyWith(fontSize: 21),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            Text(
              'Check your connection and try again.',
              style: AppText.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: 200,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.button,
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                  elevation: 0,
                ),
                onPressed: onRetry,
                child: Text('Retry', style: AppText.button),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Draws a taupe Wi-Fi glyph crossed by a lime slash, with soft shading.
class _OfflineWifiPainter extends CustomPainter {
  const _OfflineWifiPainter();

  static const _taupe = Color(0xFFA89F91);
  static const _taupeLight = Color(0xFFC4BCAF);

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 220;
    canvas.save();
    canvas.scale(sx);

    const center = Offset(110, 158);

    // Ground shadow.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(110, 184), width: 70, height: 12),
      Paint()
        ..color = const Color(0x33000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    // Arcs.
    for (final radius in const [40.0, 70.0, 100.0]) {
      final rect = Rect.fromCircle(center: center, radius: radius);
      final shadowPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 16
        ..strokeCap = StrokeCap.round
        ..color = const Color(0x2B000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      canvas.drawArc(
        rect.shift(const Offset(0, 4)),
        -3 * math.pi / 4,
        math.pi / 2,
        false,
        shadowPaint,
      );
      canvas.drawArc(
        rect,
        -3 * math.pi / 4,
        math.pi / 2,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 16
          ..strokeCap = StrokeCap.round
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_taupeLight, _taupe],
          ).createShader(rect),
      );
    }

    // Dot.
    canvas.drawCircle(
      center,
      17,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.4),
          colors: [_taupeLight, _taupe],
        ).createShader(Rect.fromCircle(center: center, radius: 17)),
    );

    // Slash.
    const from = Offset(62, 52);
    const to = Offset(172, 142);
    canvas.drawLine(
      from.translate(3, 7),
      to.translate(3, 7),
      Paint()
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round
        ..color = const Color(0x40000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawLine(
      from,
      to,
      Paint()
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFC3DC3B), Color(0xFF8FA81A)],
        ).createShader(Rect.fromPoints(from, to)),
    );
    canvas.drawLine(
      from.translate(-2, -2),
      to.translate(-2, -2),
      Paint()
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..color = const Color(0x66FFFFFF),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _OfflineWifiPainter oldDelegate) => false;
}
