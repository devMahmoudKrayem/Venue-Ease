import 'package:flutter/material.dart';

import '../controllers/venue_controller.dart';
import '../models/venue_failure.dart';
import '../models/venue_model.dart';
import 'widgets/app_colors.dart';
import 'widgets/venue_card.dart';

/// Detailed view of a single venue: full-bleed hero photo, overlapping content
/// sheet with capacity, location, hourly price, description, amenities, and
/// pinned Sprint 3 action placeholders.
class VenueDetailsView extends StatefulWidget {
  final VenueModel venue;
  final VenueController? venueController;

  const VenueDetailsView({
    super.key,
    required this.venue,
    this.venueController,
  });

  @override
  State<VenueDetailsView> createState() => _VenueDetailsViewState();
}

class _VenueDetailsViewState extends State<VenueDetailsView> {
  late VenueModel _venue = widget.venue;
  late final VenueController _venueController =
      widget.venueController ?? VenueController();

  @override
  void didUpdateWidget(covariant VenueDetailsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.venue != oldWidget.venue) {
      _venue = widget.venue;
    }
  }

  Future<void> _refreshVenue() async {
    try {
      final updated = await _venueController.fetchVenueById(_venue.id);
      if (!mounted) return;
      if (updated == null) {
        _showSnackBar('This venue is no longer available');
        return;
      }
      setState(() => _venue = updated);
    } on VenueFailure catch (e) {
      if (!mounted) return;
      _showSnackBar(e.message);
    } catch (_) {
      if (!mounted) return;
      _showSnackBar('An unexpected error occurred');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  static String _formatPricePerHour(double price) {
    if (!price.isFinite || price <= 0) return 'Price unavailable';
    final cents = (price * 100).round();
    if (cents % 100 == 0) {
      return '\$${cents ~/ 100} / hr';
    }
    return '\$${(cents / 100).toStringAsFixed(2)} / hr';
  }

  @override
  Widget build(BuildContext context) {
    final heroHeight = (MediaQuery.sizeOf(context).height * 0.42).clamp(
      240.0,
      500.0,
    );
    final venueName = _venue.name.trim().isEmpty
        ? 'Untitled venue'
        : _venue.name.trim();
    final location = _venue.location.trim().isEmpty
        ? 'Location unavailable'
        : _venue.location.trim();
    final capacity = _venue.capacity > 0
        ? '${_venue.capacity} guests'
        : 'Capacity unavailable';
    final description = _venue.description.trim().isEmpty
        ? 'No description available'
        : _venue.description.trim();

    return Scaffold(
      backgroundColor: AppColors.scaffold,
      body: Stack(
        children: [
          RefreshIndicator(
            color: AppColors.ink,
            onRefresh: _refreshVenue,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: heroHeight,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const ColoredBox(color: Color(0xFF2B2C24)),
                        VenuePhoto(
                          url: _venue.photoUrl,
                          fallbackColor: const Color(0xFF2B2C24),
                          iconColor: Colors.white54,
                          iconSize: 56,
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: [0.0, 0.3, 0.75, 1.0],
                              colors: [
                                Color(0x331C1F17),
                                Color(0x001C1F17),
                                Color(0x001C1F17),
                                Color(0x261C1F17),
                              ],
                            ),
                          ),
                        ),
                        const Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          height: 28,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppColors.scaffold,
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(28),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Event venue', style: AppText.caption),
                        const SizedBox(height: 4),
                        Text(
                          venueName,
                          style: AppText.headline.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 18),
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: _InfoCard(
                                  icon: Icons.people_outline,
                                  value: capacity,
                                  label: 'Capacity',
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _InfoCard(
                                  icon: Icons.location_on_outlined,
                                  value: location,
                                  label: 'Location',
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _InfoCard(
                          icon: Icons.payments_outlined,
                          value: _formatPricePerHour(_venue.pricePerHour),
                          label: 'Price per hour',
                        ),
                        const SizedBox(height: 20),
                        Text(
                          description,
                          style: AppText.body.copyWith(height: 1.55),
                        ),
                        const SizedBox(height: 22),
                        Text(
                          'Amenities',
                          style: AppText.rowTitle.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (_venue.amenities.isEmpty)
                          Text('No amenities listed', style: AppText.caption)
                        else
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final amenity in _venue.amenities)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.inputFill,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: AppColors.divider,
                                      width: 0.8,
                                    ),
                                  ),
                                  child: Text(
                                    amenity,
                                    style: AppText.caption.copyWith(
                                      color: AppColors.ink,
                                      fontWeight: FontWeight.w500,
                                    ),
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
          ),
          Positioned(
            top: 0,
            left: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 0, 0),
                child: Tooltip(
                  message: 'Back',
                  child: Material(
                    color: AppColors.inputFill,
                    elevation: 2,
                    shadowColor: AppColors.ink.withValues(alpha: 0.2),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.of(context).pop(),
                      child: const SizedBox(
                        width: 44,
                        height: 44,
                        child: Icon(
                          Icons.arrow_back_rounded,
                          size: 22,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomActions(),
    );
  }

  Widget _buildBottomActions() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.scaffold,
        border: Border(top: BorderSide(color: AppColors.divider, width: 0.6)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.button,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                  onPressed: () =>
                      _showSnackBar('Check Availability is coming in Sprint 3'),
                  child: Text('Check Availability', style: AppText.button),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 50,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.inputFill,
                    foregroundColor: AppColors.ink,
                    side: const BorderSide(color: AppColors.divider),
                    shape: const StadiumBorder(),
                  ),
                  onPressed: () =>
                      _showSnackBar('Request Booking is coming in Sprint 3'),
                  child: Text(
                    'Request Booking',
                    style: AppText.sheetOption.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _InfoCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.scaffold,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: AppColors.ink),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: AppText.sheetOption.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(label, style: AppText.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
