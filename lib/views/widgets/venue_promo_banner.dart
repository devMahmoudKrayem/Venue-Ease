import 'package:flutter/material.dart';

import 'app_colors.dart';

/// 60px photo banner with a left-to-right dark scrim and caption.
class VenuePromoBanner extends StatelessWidget {
  const VenuePromoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: 60,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/register_banner.png',
              fit: BoxFit.cover,
              cacheWidth: 780,
              errorBuilder: (_, _, _) => const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF2B2C24), Color(0xFF8A8D78)],
                  ),
                ),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Color(0xD11C1F17), Color(0x001C1F17)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('8 venues ready to book', style: AppText.bannerTitle),
                  const SizedBox(height: 2),
                  Text(
                    'Halls, rooms and hotel spaces',
                    style: AppText.bannerSubtitle,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
