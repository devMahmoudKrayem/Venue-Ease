import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Three tilted rounded venue showcase cards for the LoginView hero section.
class LoginVenueCollage extends StatelessWidget {
  const LoginVenueCollage({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 112,
      child: Row(
        children: [
          Expanded(
            child: _TiltedVenueCard(
              angleDegrees: 4.5,
              alignment: Alignment.centerLeft,
              fallbackColors: const [Color(0xFF2B2C24), Color(0xFF6B6F5C)],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Transform.translate(
              offset: const Offset(0, -6),
              child: _TiltedVenueCard(
                angleDegrees: -2.0,
                alignment: Alignment.center,
                fallbackColors: const [Color(0xFF3E4034), Color(0xFF8A8D78)],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _TiltedVenueCard(
              angleDegrees: -5.0,
              alignment: Alignment.centerRight,
              fallbackColors: const [Color(0xFF24261E), Color(0xFF5D614F)],
            ),
          ),
        ],
      ),
    );
  }
}

class _TiltedVenueCard extends StatelessWidget {
  final double angleDegrees;
  final Alignment alignment;
  final List<Color> fallbackColors;

  const _TiltedVenueCard({
    required this.angleDegrees,
    required this.alignment,
    required this.fallbackColors,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angleDegrees * math.pi / 180,
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.asset(
              'assets/images/register_banner.png',
              fit: BoxFit.cover,
              alignment: alignment,
              cacheWidth: 400,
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
