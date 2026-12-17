import 'package:flutter/material.dart';

import '../../models/venue_model.dart';
import 'app_colors.dart';

/// Network photo that never crashes: shows a spinner while loading and a
/// neutral icon fallback when [url] is empty or fails to load.
class VenuePhoto extends StatelessWidget {
  final String url;
  final Color fallbackColor;
  final Color iconColor;
  final double iconSize;

  const VenuePhoto({
    super.key,
    required this.url,
    this.fallbackColor = AppColors.cancelFill,
    this.iconColor = AppColors.muted,
    this.iconSize = 28,
  });

  Widget _fallback({bool loading = false}) {
    return ColoredBox(
      color: fallbackColor,
      child: Center(
        child: loading
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: iconColor,
                ),
              )
            : Icon(Icons.apartment_rounded, size: iconSize, color: iconColor),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return _fallback();
    return Image.network(
      trimmed,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return _fallback(loading: true);
      },
      errorBuilder: (_, _, _) => _fallback(),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final TextStyle style;
  final Color iconColor;

  const _MetaRow({
    required this.icon,
    required this.text,
    required this.style,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: iconColor),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            text,
            style: style,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

String _guestsLabel(VenueModel venue) => 'Up to ${venue.capacity} guests';

/// Large featured venue card with a bottom scrim and favourite button.
class VenueHeroCard extends StatefulWidget {
  final VenueModel venue;
  final VoidCallback? onTap;

  /// Called with the new local favourite state after the heart is toggled.
  final ValueChanged<bool>? onFavoriteChanged;

  const VenueHeroCard({
    super.key,
    required this.venue,
    this.onTap,
    this.onFavoriteChanged,
  });

  @override
  State<VenueHeroCard> createState() => _VenueHeroCardState();
}

class _VenueHeroCardState extends State<VenueHeroCard> {
  bool _favorite = false;

  void _toggleFavorite() {
    setState(() => _favorite = !_favorite);
    widget.onFavoriteChanged?.call(_favorite);
  }

  @override
  Widget build(BuildContext context) {
    final venue = widget.venue;
    final metaStyle = AppText.bannerSubtitle.copyWith(
      color: Colors.white.withValues(alpha: 0.85),
      fontSize: 12.5,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: SizedBox(
        height: 300,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: Color(0xFF2B2C24)),
            VenuePhoto(
              url: venue.photoUrl,
              fallbackColor: const Color(0xFF2B2C24),
              iconColor: Colors.white54,
              iconSize: 56,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.45, 1],
                  colors: [Color(0x001C1F17), Color(0xCC1C1F17)],
                ),
              ),
            ),
            Positioned.fill(
              child: Material(
                color: Colors.transparent,
                child: InkWell(onTap: widget.onTap),
              ),
            ),
            Positioned(
              top: 14,
              right: 14,
              child: Material(
                color: _favorite
                    ? AppColors.lime
                    : Colors.white.withValues(alpha: 0.85),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _toggleFavorite,
                  child: SizedBox(
                    width: 42,
                    height: 42,
                    child: Icon(
                      _favorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 22,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 18,
              child: IgnorePointer(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      venue.name.isEmpty ? 'Untitled venue' : venue.name,
                      style: AppText.sheetTitle.copyWith(color: Colors.white),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 14,
                      runSpacing: 4,
                      children: [
                        _MetaRow(
                          icon: Icons.location_on_outlined,
                          text: venue.location.isEmpty
                              ? 'Location unavailable'
                              : venue.location,
                          style: metaStyle,
                          iconColor: Colors.white,
                        ),
                        _MetaRow(
                          icon: Icons.people_outline,
                          text: _guestsLabel(venue),
                          style: metaStyle,
                          iconColor: Colors.white,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact horizontal venue card used in the "All venues" list.
class VenueCard extends StatelessWidget {
  final VenueModel venue;
  final VoidCallback? onTap;

  const VenueCard({super.key, required this.venue, this.onTap});

  @override
  Widget build(BuildContext context) {
    final metaStyle = AppText.caption.copyWith(fontSize: 12.5);
    return Material(
      color: AppColors.inputFill,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  width: 84,
                  height: 84,
                  child: VenuePhoto(url: venue.photoUrl),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      venue.name.isEmpty ? 'Untitled venue' : venue.name,
                      style: AppText.rowTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    _MetaRow(
                      icon: Icons.location_on_outlined,
                      text: venue.location.isEmpty
                          ? 'Location unavailable'
                          : venue.location,
                      style: metaStyle,
                      iconColor: AppColors.label,
                    ),
                    const SizedBox(height: 4),
                    _MetaRow(
                      icon: Icons.people_outline,
                      text: _guestsLabel(venue),
                      style: metaStyle,
                      iconColor: AppColors.label,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: AppColors.cancelFill,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.chevron_right_rounded,
                  size: 22,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );
  }
}
