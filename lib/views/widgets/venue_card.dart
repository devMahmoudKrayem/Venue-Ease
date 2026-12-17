import 'package:flutter/material.dart';

import '../../models/venue_model.dart';
import 'app_colors.dart';

/// Card displaying a venue's photo, name, capacity, and location.
class VenueCard extends StatelessWidget {
  final VenueModel venue;
  final VoidCallback? onTap;

  const VenueCard({super.key, required this.venue, this.onTap});

  @override
  Widget build(BuildContext context) {
    final trimmedPhotoUrl = venue.photoUrl.trim();
    final hasPhoto = trimmedPhotoUrl.isNotEmpty;

    return Material(
      color: AppColors.inputFill,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.divider),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 176,
              child: hasPhoto
                  ? Image.network(
                      trimmedPhotoUrl,
                      width: double.infinity,
                      height: 176,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const _VenuePhotoPlaceholder(isLoading: true);
                      },
                      errorBuilder: (_, _, _) => const _VenuePhotoPlaceholder(),
                    )
                  : const _VenuePhotoPlaceholder(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    venue.name.isEmpty ? 'Untitled Venue' : venue.name,
                    style: AppText.rowTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: AppColors.muted,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          venue.location.isEmpty
                              ? 'Location unavailable'
                              : venue.location,
                          style: AppText.caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.sheetGroup,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.people_outline,
                              size: 15,
                              color: AppColors.ink,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${venue.capacity} guests',
                              style: AppText.caption.copyWith(
                                color: AppColors.ink,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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

class _VenuePhotoPlaceholder extends StatelessWidget {
  final bool isLoading;

  const _VenuePhotoPlaceholder({this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.cancelFill,
      child: Center(
        child: isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: AppColors.ink,
                ),
              )
            : const Icon(
                Icons.apartment_rounded,
                size: 40,
                color: AppColors.muted,
              ),
      ),
    );
  }
}
