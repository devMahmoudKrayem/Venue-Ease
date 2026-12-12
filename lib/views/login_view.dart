import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';
import '../models/auth_failure.dart';
import 'admin_dashboard_view.dart';
import 'customer_home_view.dart';
import 'register_view.dart';
import 'widgets/app_colors.dart';
import 'widgets/login_venue_collage.dart';
import 'widgets/network_error_banner.dart';
import 'widgets/venue_logo.dart';

class LoginView extends StatefulWidget {
  final AuthController? authController;

  const LoginView({super.key, this.authController});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late final AuthController _authController =
      widget.authController ?? AuthController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _showNetworkError = false;
  String? _emailError;
  String? _passwordError;
  String? _wrongCredentialsError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _handleSignIn() async {
    final emailErr = _authController.validateLoginEmail(_emailController.text);
    final passwordErr = _authController.validateLoginPassword(
      _passwordController.text,
    );

    setState(() {
      _showNetworkError = false;
      _wrongCredentialsError = null;
      _emailError = emailErr;
      _passwordError = passwordErr;
    });

    if (emailErr != null || passwordErr != null) return;

    setState(() => _isLoading = true);

    try {
      final user = await _authController.signIn(
        email: _emailController.text,
        password: _passwordController.text,
      );

      if (!mounted) return;
      final Widget destination = user.role == 'admin'
          ? AdminDashboardView(user: user, authController: _authController)
          : CustomerHomeView(user: user, authController: _authController);

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => destination),
        (_) => false,
      );
    } on AuthFailure catch (e) {
      if (!mounted) return;
      if (e.isInvalidCredentials) {
        setState(() => _wrongCredentialsError = 'Incorrect email or password');
      } else if (e.isNetworkError) {
        setState(() => _showNetworkError = true);
      } else {
        _showMessage(e.message);
      }
    } catch (_) {
      if (!mounted) return;
      _showMessage('An unexpected error occurred');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openForgotPasswordSheet() async {
    final resetController = TextEditingController(
      text: _emailController.text.trim(),
    );
    String? sheetError;
    bool sending = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.sheet,
      barrierColor: AppColors.dim,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                16,
                24,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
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
                  const SizedBox(height: 18),
                  Text('Reset password', style: AppText.sheetTitle),
                  const SizedBox(height: 6),
                  Text(
                    'Enter your email and we will send you a password reset link.',
                    style: AppText.caption,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: resetController,
                    enabled: !sending,
                    keyboardType: TextInputType.emailAddress,
                    decoration: _inputDecoration(
                      'name@example.com',
                      hasError: sheetError != null,
                    ),
                    style: AppText.fieldValue,
                    onChanged: (_) {
                      if (sheetError != null) {
                        setSheetState(() => sheetError = null);
                      }
                    },
                  ),
                  if (sheetError != null) ...[
                    const SizedBox(height: 6),
                    Text(sheetError!, style: AppText.error),
                  ],
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.button,
                        foregroundColor: Colors.white,
                        shape: const StadiumBorder(),
                        elevation: 0,
                      ),
                      onPressed: sending
                          ? null
                          : () async {
                              final err = _authController.validateLoginEmail(
                                resetController.text,
                              );
                              if (err != null) {
                                setSheetState(() => sheetError = err);
                                return;
                              }
                              setSheetState(() => sending = true);
                              try {
                                await _authController.sendPasswordResetEmail(
                                  resetController.text,
                                );
                                if (!sheetContext.mounted) return;
                                Navigator.of(sheetContext).pop();
                                _showMessage(
                                  'Password reset link sent to ${resetController.text.trim()}',
                                );
                              } on AuthFailure catch (e) {
                                setSheetState(() {
                                  sending = false;
                                  sheetError = e.message;
                                });
                              } catch (_) {
                                setSheetState(() {
                                  sending = false;
                                  sheetError = 'Could not send reset email';
                                });
                              }
                            },
                      child: Text(
                        sending ? 'Sending...' : 'Send reset link',
                        style: AppText.button,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    resetController.dispose();
  }

  void _openCreateAccount() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RegisterView(authController: _authController),
      ),
    );
  }

  OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );

  InputDecoration _inputDecoration(
    String hint, {
    required bool hasError,
    Widget? suffix,
  }) {
    final idleBorder = hasError
        ? _border(AppColors.error, 1.5)
        : _border(AppColors.border);
    final focusedBorder = hasError
        ? _border(AppColors.error, 1.5)
        : _border(AppColors.ink, 1.5);

    return InputDecoration(
      hintText: hint,
      hintStyle: AppText.fieldHint,
      filled: true,
      fillColor: AppColors.inputFill,
      isDense: true,
      suffixIcon: suffix,
      suffixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      contentPadding: EdgeInsets.fromLTRB(16, 16, suffix == null ? 16 : 6, 16),
      border: idleBorder,
      enabledBorder: idleBorder,
      disabledBorder: idleBorder,
      focusedBorder: focusedBorder,
    );
  }

  @override
  Widget build(BuildContext context) {
    final passwordSubError = _passwordError ?? _wrongCredentialsError;

    return Scaffold(
      backgroundColor: AppColors.scaffold,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Left-aligned brand header (no back button).
                            Row(
                              children: [
                                const VenueLogoMark(),
                                const SizedBox(width: 10),
                                Text('VenueEase', style: AppText.wordmark),
                              ],
                            ),
                            const SizedBox(height: 18),
                            // 3-line Hero Headline with inline lime pill.
                            Text('Every event', style: AppText.loginHero),
                            const SizedBox(height: 2),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  width: 82,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: AppColors.lime,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text('deserves', style: AppText.loginHero),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text('the right room.', style: AppText.loginHero),
                            const SizedBox(height: 10),
                            Text(
                              'Sign in to browse venues, check open dates and follow your booking requests.',
                              style: AppText.body,
                            ),
                            const SizedBox(height: 20),
                            const LoginVenueCollage(),
                            const SizedBox(height: 20),
                            Opacity(
                              opacity: _isLoading ? 0.55 : 1,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Email', style: AppText.fieldLabel),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: _emailController,
                                    enabled: !_isLoading,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    style: AppText.fieldValue,
                                    cursorColor: AppColors.ink,
                                    decoration: _inputDecoration(
                                      'name@example.com',
                                      hasError: _emailError != null,
                                    ),
                                    onChanged: (_) {
                                      if (_emailError != null ||
                                          _wrongCredentialsError != null) {
                                        setState(() {
                                          _emailError = null;
                                          _wrongCredentialsError = null;
                                        });
                                      }
                                    },
                                  ),
                                  if (_emailError != null) ...[
                                    const SizedBox(height: 6),
                                    Text(_emailError!, style: AppText.error),
                                  ],
                                  const SizedBox(height: 14),
                                  Text('Password', style: AppText.fieldLabel),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: _passwordController,
                                    enabled: !_isLoading,
                                    obscureText: _obscurePassword,
                                    textInputAction: TextInputAction.done,
                                    onSubmitted: (_) {
                                      if (!_isLoading) _handleSignIn();
                                    },
                                    style: AppText.fieldValue,
                                    cursorColor: AppColors.ink,
                                    decoration: _inputDecoration(
                                      'Your password',
                                      hasError: passwordSubError != null,
                                      suffix: IconButton(
                                        tooltip: _obscurePassword
                                            ? 'Show password'
                                            : 'Hide password',
                                        onPressed: _isLoading
                                            ? null
                                            : () => setState(
                                                () => _obscurePassword =
                                                    !_obscurePassword,
                                              ),
                                        icon: Icon(
                                          _obscurePassword
                                              ? Icons.visibility_off_outlined
                                              : Icons.visibility_outlined,
                                          size: 20,
                                          color: AppColors.muted,
                                        ),
                                      ),
                                    ),
                                    onChanged: (_) {
                                      if (_passwordError != null ||
                                          _wrongCredentialsError != null) {
                                        setState(() {
                                          _passwordError = null;
                                          _wrongCredentialsError = null;
                                        });
                                      }
                                    },
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: passwordSubError != null
                                            ? Text(
                                                passwordSubError,
                                                style: AppText.error,
                                              )
                                            : const SizedBox.shrink(),
                                      ),
                                      const SizedBox(width: 8),
                                      InkWell(
                                        onTap: _isLoading
                                            ? null
                                            : _openForgotPasswordSheet,
                                        borderRadius: BorderRadius.circular(6),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 4,
                                          ),
                                          child: Text(
                                            'Forgot password?',
                                            style: AppText.link,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            const SizedBox(height: 20),
                            SizedBox(
                              height: 56,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.button,
                                  foregroundColor: Colors.white,
                                  disabledBackgroundColor: AppColors.button,
                                  disabledForegroundColor: Colors.white,
                                  shape: const StadiumBorder(),
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 28,
                                  ),
                                ),
                                onPressed: _isLoading ? null : _handleSignIn,
                                child: _isLoading
                                    ? Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2.2,
                                              color: AppColors.lime,
                                              backgroundColor: Color(
                                                0x40FFFFFF,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Text(
                                            'Signing in',
                                            style: AppText.button,
                                          ),
                                        ],
                                      )
                                    : Text('Sign in', style: AppText.button),
                              ),
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              height: 44,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'New to VenueEase?',
                                    style: AppText.caption,
                                  ),
                                  const SizedBox(width: 6),
                                  InkWell(
                                    onTap: _isLoading
                                        ? null
                                        : _openCreateAccount,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      child: Text(
                                        'Create account',
                                        style: AppText.link,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            if (_showNetworkError)
              Positioned(
                top: 12,
                left: 20,
                right: 20,
                child: NetworkErrorBanner(
                  onDismiss: () => setState(() => _showNetworkError = false),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
