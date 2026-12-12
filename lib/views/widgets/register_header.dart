import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'venue_logo.dart';

/// Top bar: 44px circular back button, centered logo + wordmark.
class RegisterHeader extends StatelessWidget {
  final VoidCallback? onBack;

  const RegisterHeader({super.key, this.onBack});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            width: 44,
            height: 44,
            child: Material(
              color: AppColors.inputFill,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onBack,
                child: const Icon(
                  Icons.arrow_back,
                  size: 20,
                  color: AppColors.ink,
                  semanticLabel: 'Back',
                ),
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const VenueLogoMark(),
              const SizedBox(width: 10),
              Text('VenueEase', style: AppText.wordmark),
            ],
          ),
          const SizedBox(width: 44),
        ],
      ),
    );
  }
}
