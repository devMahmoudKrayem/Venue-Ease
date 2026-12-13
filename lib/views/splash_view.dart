import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/auth_controller.dart';
import '../models/user_model.dart';
import 'admin_dashboard_view.dart';
import 'customer_home_view.dart';
import 'login_view.dart';
import 'widgets/app_colors.dart';
import 'widgets/venue_logo.dart';

/// Full-screen brand splash and session-checking screen.
///
/// Displays the VenueEase mark and tagline for [initialDelay], then fades the
/// bottom status area into a loading indicator while checking the current
/// Firebase session (for at least [minLoadingDuration]) before transitioning
/// cleanly to [LoginView], [CustomerHomeView], or [AdminDashboardView].
class SplashView extends StatefulWidget {
  final AuthController? authController;
  final Duration initialDelay;
  final Duration minLoadingDuration;

  const SplashView({
    super.key,
    this.authController,
    this.initialDelay = const Duration(milliseconds: 900),
    this.minLoadingDuration = const Duration(milliseconds: 800),
  });

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  late final AuthController _authController =
      widget.authController ?? AuthController();

  bool _isCheckingSession = false;
  Timer? _activeTimer;

  @override
  void initState() {
    super.initState();
    _startFlow();
  }

  @override
  void dispose() {
    _activeTimer?.cancel();
    super.dispose();
  }

  Future<void> _cancellableDelay(Duration duration) {
    if (duration <= Duration.zero) return Future.value();
    final completer = Completer<void>();
    _activeTimer?.cancel();
    _activeTimer = Timer(duration, () {
      if (!completer.isCompleted) completer.complete();
    });
    return completer.future;
  }

  Future<void> _startFlow() async {
    await _cancellableDelay(widget.initialDelay);
    if (!mounted) return;

    setState(() => _isCheckingSession = true);

    final results = await Future.wait<dynamic>([
      _authController.checkCurrentSession(),
      _cancellableDelay(widget.minLoadingDuration),
    ]);
    if (!mounted) return;

    final user = results.first as UserModel?;
    _navigateNext(user);
  }

  void _navigateNext(UserModel? user) {
    final Widget destination;
    if (user != null && user.role == 'admin') {
      destination = AdminDashboardView(
        user: user,
        authController: _authController,
      );
    } else if (user != null) {
      destination = CustomerHomeView(
        user: user,
        authController: _authController,
      );
    } else {
      destination = LoginView(authController: _authController);
    }

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, _, _) => destination,
        transitionsBuilder: (_, animation, _, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.lime,
      systemNavigationBarIconBrightness: Brightness.dark,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        backgroundColor: AppColors.lime,
        body: SafeArea(
          child: Stack(
            children: [
              // Centered brand block stays completely fixed across phases.
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const VenueLogoMark(
                      size: 88,
                      color: AppColors.ink,
                      showDot: false,
                    ),
                    const SizedBox(height: 16),
                    Text('VenueEase', style: AppText.splashWordmark),
                  ],
                ),
              ),
              // Bottom status area swaps smoothly without shifting center.
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 40),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: _isCheckingSession
                        ? Column(
                            key: const ValueKey('checking'),
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 28,
                                height: 28,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  valueColor: const AlwaysStoppedAnimation(
                                    AppColors.ink,
                                  ),
                                  backgroundColor: AppColors.ink.withValues(
                                    alpha: 0.2,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Checking your session',
                                style: AppText.splashStatus,
                              ),
                            ],
                          )
                        : Text(
                            'Halls, rooms and event venues',
                            key: const ValueKey('tagline'),
                            style: AppText.splashStatus,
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
