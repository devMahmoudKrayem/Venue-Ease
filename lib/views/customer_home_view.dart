import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';
import '../controllers/venue_controller.dart';
import '../models/user_model.dart';
import '../models/venue_failure.dart';
import '../models/venue_model.dart';
import 'login_view.dart';
import 'widgets/app_colors.dart';
import 'widgets/venue_card.dart';
import 'widgets/venue_logo.dart';

/// Customer home screen displaying the signed-in profile bar and browsable venues.
class CustomerHomeView extends StatefulWidget {
  final UserModel user;
  final AuthController? authController;
  final VenueController? venueController;

  const CustomerHomeView({
    super.key,
    required this.user,
    this.authController,
    this.venueController,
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
  List<VenueModel> _venues = const [];
  String? _errorMessage;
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
        _errorMessage = null;
      });
    }

    try {
      final venues = await _venueController.fetchVenues();
      if (!mounted || requestId != _loadRequestId) return;
      setState(() {
        _venues = venues;
        _errorMessage = null;
        _isLoading = false;
      });
    } on VenueFailure catch (e) {
      if (!mounted || requestId != _loadRequestId) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted || requestId != _loadRequestId) return;
      setState(() {
        _errorMessage = VenueFailure.connectionErrorMessage;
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

  @override
  Widget build(BuildContext context) {
    final photoUrl = widget.user.photoUrl;
    final hasPhoto = photoUrl != null && photoUrl.isNotEmpty;
    final displayName = widget.user.fullName.isEmpty
        ? 'User'
        : widget.user.fullName;

    return Scaffold(
      backgroundColor: AppColors.scaffold,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const VenueLogoMark(),
                      const SizedBox(width: 10),
                      Text('VenueEase', style: AppText.wordmark),
                      const Spacer(),
                      TextButton(
                        onPressed: _signingOut ? null : _handleSignOut,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.ink,
                          backgroundColor: AppColors.inputFill,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          shape: const StadiumBorder(
                            side: BorderSide(color: AppColors.divider),
                          ),
                        ),
                        child: Text(
                          'Sign out',
                          style: AppText.sheetOption.copyWith(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.inputFill,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: AppColors.lime,
                          backgroundImage: hasPhoto
                              ? NetworkImage(photoUrl)
                              : null,
                          onBackgroundImageError: hasPhoto ? (_, _) {} : null,
                          child: hasPhoto
                              ? null
                              : const Icon(
                                  Icons.person_outline,
                                  color: AppColors.ink,
                                  size: 20,
                                ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Customer Home', style: AppText.caption),
                              const SizedBox(height: 1),
                              Text(
                                displayName,
                                style: AppText.rowTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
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
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Browse venues', style: AppText.sheetTitle),
                ],
              ),
            ),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.ink),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: AppColors.errorSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.wifi_off_rounded,
                  size: 26,
                  color: AppColors.error,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                style: AppText.body.copyWith(color: AppColors.ink),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 46,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.button,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                  ),
                  onPressed: () => _loadVenues(),
                  child: Text('Retry', style: AppText.button),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_venues.isEmpty) {
      return RefreshIndicator(
        color: AppColors.ink,
        onRefresh: () => _loadVenues(showSpinner: false),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: const BoxDecoration(
                            color: AppColors.cancelFill,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.apartment_outlined,
                            size: 26,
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
                ),
              ),
            );
          },
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.ink,
      onRefresh: () => _loadVenues(showSpinner: false),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        itemCount: _venues.length,
        itemBuilder: (context, index) {
          final isLast = index == _venues.length - 1;
          return Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
            child: VenueCard(venue: _venues[index]),
          );
        },
      ),
    );
  }
}
