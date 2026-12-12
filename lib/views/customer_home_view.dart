import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';
import '../models/user_model.dart';
import 'login_view.dart';
import 'widgets/app_colors.dart';
import 'widgets/venue_logo.dart';

/// Sprint 1 shell for authenticated customers.
class CustomerHomeView extends StatefulWidget {
  final UserModel user;
  final AuthController? authController;

  const CustomerHomeView({super.key, required this.user, this.authController});

  @override
  State<CustomerHomeView> createState() => _CustomerHomeViewState();
}

class _CustomerHomeViewState extends State<CustomerHomeView> {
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
    final photoUrl = widget.user.photoUrl;
    final hasPhoto = photoUrl != null && photoUrl.isNotEmpty;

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
              Text('Customer Home', style: AppText.headline),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.inputFill,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: AppColors.lime,
                      backgroundImage: hasPhoto ? NetworkImage(photoUrl) : null,
                      child: hasPhoto
                          ? null
                          : const Icon(
                              Icons.person_outline,
                              color: AppColors.ink,
                              size: 28,
                            ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.user.fullName.isEmpty
                                ? 'Customer'
                                : widget.user.fullName,
                            style: AppText.rowTitle,
                          ),
                          const SizedBox(height: 2),
                          Text(widget.user.email, style: AppText.caption),
                          const SizedBox(height: 8),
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
