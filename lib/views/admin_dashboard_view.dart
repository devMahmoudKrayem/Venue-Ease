import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';
import '../models/user_model.dart';
import 'login_view.dart';
import 'widgets/app_colors.dart';
import 'widgets/venue_logo.dart';

/// Sprint 1 shell for authenticated venue administrators.
class AdminDashboardView extends StatefulWidget {
  final UserModel user;
  final AuthController? authController;

  const AdminDashboardView({
    super.key,
    required this.user,
    this.authController,
  });

  @override
  State<AdminDashboardView> createState() => _AdminDashboardViewState();
}

class _AdminDashboardViewState extends State<AdminDashboardView> {
  late final AuthController _authController =
      widget.authController ?? AuthController();
  bool _signingOut = false;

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
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const VenueLogoMark(),
                  const SizedBox(width: 10),
                  Text('VenueEase', style: AppText.wordmark),
                ],
              ),
              const SizedBox(height: 28),
              Text('Admin Dashboard', style: AppText.headline),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.inputFill,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.user.fullName.isEmpty
                          ? 'Administrator'
                          : widget.user.fullName,
                      style: AppText.rowTitle,
                    ),
                    const SizedBox(height: 2),
                    Text(widget.user.email, style: AppText.caption),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.button,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        widget.user.role,
                        style: AppText.fieldLabel.copyWith(
                          color: AppColors.lime,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.button,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                  onPressed: _signingOut ? null : _handleSignOut,
                  child: Text('Sign out', style: AppText.button),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
