import 'package:flutter/material.dart';

/// Responsive 3-photo venue collage matching Figma node 4:3 geometry.
class LoginVenueCollage extends StatelessWidget {
  const LoginVenueCollage({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const horizontalInset = 9.0;
        final availableWidth = (constraints.maxWidth - (horizontalInset * 2))
            .clamp(0.0, double.infinity);
        final gap = (availableWidth * 0.068).clamp(18.0, 24.0);
        final cardWidth = ((availableWidth - (gap * 2)) / 3).clamp(
          48.0,
          double.infinity,
        );
        final cardHeight = cardWidth * 1.03;

        return Container(
          height: cardHeight + 24,
          padding: const EdgeInsets.symmetric(horizontal: horizontalInset),
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _TiltedVenueCard(
                assetPath: 'assets/images/login_venue_1.jpg',
                width: cardWidth,
                height: cardHeight,
                angleRadians: 0.091,
                yOffset: 6,
              ),
              SizedBox(width: gap),
              _TiltedVenueCard(
                assetPath: 'assets/images/login_venue_2.jpg',
                width: cardWidth,
                height: cardHeight,
                angleRadians: -0.035,
                yOffset: -6,
              ),
              SizedBox(width: gap),
              _TiltedVenueCard(
                assetPath: 'assets/images/login_venue_3.jpg',
                width: cardWidth,
                height: cardHeight,
                angleRadians: -0.096,
                yOffset: 6,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TiltedVenueCard extends StatelessWidget {
  final String assetPath;
  final double width;
  final double height;
  final double angleRadians;
  final double yOffset;

  const _TiltedVenueCard({
    required this.assetPath,
    required this.width,
    required this.height,
    required this.angleRadians,
    required this.yOffset,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(0, yOffset),
      child: Transform.rotate(
        angle: angleRadians,
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.asset(
              assetPath,
              width: width,
              height: height,
              fit: BoxFit.cover,
              cacheWidth: 300,
            ),
          ),
        ),
      ),
    );
  }
}
