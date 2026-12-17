import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';
import '../controllers/venue_controller.dart';
import '../models/user_model.dart';
import '../models/venue_model.dart';
import 'login_view.dart';
import 'widgets/app_colors.dart';
import 'widgets/venue_card.dart';

/// Customer home: greeting header, featured venue, venue list and bottom nav.
class CustomerHomeView extends StatefulWidget {
  final UserModel user;
  final AuthController? authController;
  final VenueController? venueController;

  /// Optional clock used for the greeting (defaults to [DateTime.now]).
  final DateTime Function()? clock;

  const CustomerHomeView({
    super.key,
    required this.user,
    this.authController,
    this.venueController,
    this.clock,
  });

  @override
  State<CustomerHomeView> createState() => _CustomerHomeViewState();
}

class _CustomerHomeViewState extends State<CustomerHomeView> {
  late final AuthController _authController =
      widget.authController ?? AuthController();
  late final VenueController _venueController =
      widget.venueController ?? VenueController();

  bool _signingOut = false;
  bool _isLoading = true;
  bool _hasError = false;
  List<VenueModel> _venues = const [];
  int _loadRequestId = 0;

  @override
  void initState() {
    super.initState();
    _loadVenues();
  }

  Future<void> _loadVenues({bool showSpinner = true}) async {
    final requestId = ++_loadRequestId;
    if (showSpinner && mounted) {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });
    }
    try {
      final venues = await _venueController.fetchVenues();
      if (!mounted || requestId != _loadRequestId) return;
      setState(() {
        _venues = venues;
        _hasError = false;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted || requestId != _loadRequestId) return;
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  Future<void> _handleSignOut() async {
    setState(() => _signingOut = true);
    try {
      await _authController.signOut();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => LoginView(authController: _authController),
        ),
        (_) => false,
      );
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  void _showSoon(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(24, 0, 24, 100),
        ),
      );
  }

  String get _greeting {
    final hour = (widget.clock ?? DateTime.now)().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String get _displayName =>
      widget.user.fullName.isEmpty ? 'User' : widget.user.fullName;

  void _openProfile() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.sheet,
      barrierColor: AppColors.dim,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  _UserAvatar(url: widget.user.photoUrl, size: 56),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_displayName, style: AppText.rowTitle),
                        const SizedBox(height: 2),
                        Text(widget.user.email, style: AppText.caption),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.lime,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    widget.user.role,
                    style: AppText.fieldLabel.copyWith(
                      color: AppColors.ink,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.button,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                  onPressed: _signingOut
                      ? null
                      : () {
                          Navigator.of(sheetContext).pop();
                          _handleSignOut();
                        },
                  child: Text('Sign out', style: AppText.button),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(),
                Expanded(child: _buildBody()),
              ],
            ),
            Positioned(left: 24, right: 24, bottom: 16, child: _buildNav()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 8),
      child: Row(
        children: [
          _UserAvatar(url: widget.user.photoUrl, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_greeting, style: AppText.caption),
                Text(
                  _displayName,
                  style: AppText.rowTitle.copyWith(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Tooltip(
            message: 'Notifications',
            child: Material(
              color: AppColors.inputFill,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => _showSoon('Notifications coming soon'),
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Icon(
                        Icons.notifications_none_rounded,
                        size: 22,
                        color: AppColors.ink,
                      ),
                      Positioned(
                        top: 10,
                        right: 11,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.lime,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeadline() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Find a venue for', style: AppText.headline),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text('your next ', style: AppText.headline),
              Container(
                width: 78,
                height: 30,
                decoration: BoxDecoration(
                  color: AppColors.lime,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Text(' event.', style: AppText.headline),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeadline(),
            const Expanded(
              child: Center(
                child: CircularProgressIndicator(color: AppColors.ink),
              ),
            ),
          ],
        ),
      );
    }

    if (_hasError) return _buildError();

    return RefreshIndicator(
      color: AppColors.ink,
      onRefresh: () => _loadVenues(showSpinner: false),
      child: _venues.isEmpty ? _buildEmpty() : _buildList(),
    );
  }

  Widget _buildError() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeadline(),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 90),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 84,
                      height: 84,
                      decoration: const BoxDecoration(
                        color: AppColors.inputFill,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Container(
                          width: 52,
                          height: 52,
                          decoration: const BoxDecoration(
                            color: AppColors.lime,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.wifi_off_rounded,
                            size: 26,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Could not load venues',
                      style: AppText.sheetTitle.copyWith(fontSize: 20),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Check your connection and try again',
                      style: AppText.body,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.button,
                          foregroundColor: Colors.white,
                          shape: const StadiumBorder(),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 36),
                        ),
                        onPressed: () => _loadVenues(),
                        child: Text('Retry', style: AppText.button),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeadline(),
          const SizedBox(height: 70),
          Center(
            child: Column(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: const BoxDecoration(
                    color: AppColors.inputFill,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.apartment_outlined,
                    size: 28,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'No venues are available yet',
                  style: AppText.rowTitle,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    var heroIndex = _venues.indexWhere((v) => v.photoUrl.trim().isNotEmpty);
    if (heroIndex < 0) heroIndex = 0;
    final hero = _venues[heroIndex];
    final rest = _venues.length > 1
        ? [
            for (var i = 0; i < _venues.length; i++)
              if (i != heroIndex) _venues[i],
          ]
        : _venues;
    final total = _venues.length;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 110),
      children: [
        _buildHeadline(),
        const SizedBox(height: 18),
        VenueHeroCard(
          venue: hero,
          onFavoriteTap: () => _showSoon('Favorites coming soon'),
        ),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'All venues',
              style: AppText.rowTitle.copyWith(fontWeight: FontWeight.w500),
            ),
            Text(
              total == 1 ? '1 venue' : '$total venues',
              style: AppText.caption,
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final venue in rest)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: VenueCard(venue: venue),
          ),
      ],
    );
  }

  Widget _buildNav() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.14),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: AppColors.lime,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.grid_view_rounded,
                  size: 22,
                  color: AppColors.ink,
                ),
                const SizedBox(width: 8),
                Text(
                  'Venues',
                  style: AppText.sheetOption.copyWith(fontSize: 15),
                ),
              ],
            ),
          ),
          _NavIcon(
            label: 'Bookings',
            icon: Icons.calendar_today_outlined,
            onTap: () => _showSoon('Coming soon'),
          ),
          _NavIcon(
            label: 'Favorites',
            icon: Icons.favorite_border_rounded,
            onTap: () => _showSoon('Coming soon'),
          ),
          _NavIcon(
            label: 'Profile',
            icon: Icons.person_outline_rounded,
            onTap: _openProfile,
          ),
        ],
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _NavIcon({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 52,
          height: 52,
          child: Icon(icon, size: 24, color: AppColors.ink),
        ),
      ),
    );
  }
}

class _UserAvatar extends StatelessWidget {
  final String? url;
  final double size;

  const _UserAvatar({required this.url, required this.size});

  @override
  Widget build(BuildContext context) {
    final trimmed = url?.trim() ?? '';
    final fallback = Container(
      width: size,
      height: size,
      color: AppColors.lime,
      child: Icon(Icons.person_outline, size: size * 0.5, color: AppColors.ink),
    );
    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: trimmed.isEmpty
            ? fallback
            : Image.network(
                trimmed,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
                loadingBuilder: (context, child, progress) =>
                    progress == null ? child : fallback,
              ),
      ),
    );
  }
}
