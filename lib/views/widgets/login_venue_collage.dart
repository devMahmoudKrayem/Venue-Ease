import 'package:flutter/material.dart';

/// Compact centered 3-photo venue showcase collage matching Figma node 4:3.
class LoginVenueCollage extends StatelessWidget {
  const LoginVenueCollage({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 112,
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _TiltedVenueCard(
              assetPath: 'assets/images/login_venue_1.jpg',
              angleRadians: 0.085,
              yOffset: 6,
              fallbackColors: [Color(0xFF6B6556), Color(0xFFACA593)],
            ),
            SizedBox(width: 14),
            _TiltedVenueCard(
              assetPath: 'assets/images/login_venue_2.jpg',
              angleRadians: -0.035,
              yOffset: -4,
              fallbackColors: [Color(0xFF8C5B32), Color(0xFFD9A35F)],
            ),
            SizedBox(width: 14),
            _TiltedVenueCard(
              assetPath: 'assets/images/login_venue_3.jpg',
              angleRadians: -0.085,
              yOffset: 6,
              fallbackColors: [Color(0xFF473A2B), Color(0xFF8E7B64)],
            ),
          ],
        ),
      ),
    );
  }
}

class _TiltedVenueCard extends StatelessWidget {
  final String assetPath;
  final double angleRadians;
  final double yOffset;
  final List<Color> fallbackColors;

  const _TiltedVenueCard({
    required this.assetPath,
    required this.angleRadians,
    required this.yOffset,
    required this.fallbackColors,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(0, yOffset),
      child: Transform.rotate(
        angle: angleRadians,
        child: Container(
          width: 88,
          height: 96,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.09),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.asset(
              assetPath,
              width: 88,
              height: 96,
              fit: BoxFit.cover,
              cacheWidth: 264,
              errorBuilder: (_, _, _) => DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: fallbackColors,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
