import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../controllers/auth_controller.dart';
import '../controllers/permission_controller.dart';
import 'customer_home_view.dart';
import 'login_view.dart';
import 'widgets/app_colors.dart';
import 'widgets/profile_photo_row.dart';
import 'widgets/profile_photo_sheet.dart';
import 'widgets/register_header.dart';
import 'widgets/venue_promo_banner.dart';

class RegisterView extends StatefulWidget {
  final AuthController? authController;
  final PermissionController permissionController;
  final VoidCallback? onSignIn;
  final ImagePicker? imagePicker;

  const RegisterView({
    super.key,
    this.authController,
    this.permissionController = const PermissionController(),
    this.onSignIn,
    this.imagePicker,
  });

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late final AuthController _authController =
      widget.authController ?? AuthController();
  late final ImagePicker _picker = widget.imagePicker ?? ImagePicker();

  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _photoPath;
  Uint8List? _photoBytes;
  String? _photoFilename;
  String? _emailTakenError;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(
    String message, {
    SnackBarAction? action,
    Duration duration = const Duration(seconds: 4),
  }) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), action: action, duration: duration),
      );
  }

  Future<void> _handlePhotoTap() async {
    // The sheet is fully closed before any permission dialog is shown.
    final action = await showProfilePhotoSheet(context);
    if (action == null || !mounted) return;
    switch (action) {
      case ProfilePhotoAction.remove:
        setState(() {
          _photoPath = null;
          _photoBytes = null;
          _photoFilename = null;
        });
      case ProfilePhotoAction.takePhoto:
        await _pickWithPermission(ImageSource.camera);
      case ProfilePhotoAction.chooseFromLibrary:
        await _pickWithPermission(ImageSource.gallery);
    }
  }

  Future<void> _pickWithPermission(ImageSource source) async {
    final isCamera = source == ImageSource.camera;
    final permissions = widget.permissionController;
    final result = isCamera
        ? await permissions.requestCameraPermission()
        : await permissions.requestGalleryPermission();
    if (!mounted) return;

    final target = isCamera ? 'Camera' : 'Gallery';
    switch (result) {
      case MediaPermissionResult.granted:
        await _pick(source);
      case MediaPermissionResult.denied:
        _showMessage(
          '$target access is needed to ${isCamera ? 'take' : 'pick'} a profile photo.',
        );
      case MediaPermissionResult.permanentlyDenied:
        _showMessage(
          '$target access is blocked. Enable it in Settings to add a profile photo.',
          action: SnackBarAction(
            label: 'Open Settings',
            onPressed: permissions.openDeviceSettings,
          ),
        );
    }
  }

  Future<void> _pick(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );
      if (file == null || !mounted) return;

      final bytes = await file.readAsBytes();
      final rawName = file.name.isNotEmpty ? file.name : file.path;
      final nameForValidation = rawName.split(RegExp(r'[\\/]')).last;
      final error = _authController.validateProfileImage(
        nameForValidation,
        bytes.length,
      );
      if (error != null) {
        _showMessage(error);
        return;
      }
      if (mounted) {
        setState(() {
          _photoPath = file.path;
          _photoBytes = bytes;
          _photoFilename = nameForValidation;
        });
      }
    } catch (e) {
      debugPrint('Profile photo pick failed: $e');
      _showMessage('Could not access the photo');
    }
  }

  Future<void> _handleRegister() async {
    setState(() => _emailTakenError = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final result = await _authController.registerCustomer(
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        profileImagePath: _photoPath,
        profileImageBytes: _photoBytes,
        profileImageFilename: _photoFilename,
      );

      final photoError = result.photoUploadError;
      _showMessage(
        photoError == null
            ? 'Account created successfully!'
            : 'Account created, but your profile photo was not uploaded: $photoError',
        duration: photoError == null
            ? const Duration(seconds: 4)
            : const Duration(seconds: 6),
      );
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => CustomerHomeView(
            user: result.user,
            authController: _authController,
          ),
        ),
        (_) => false,
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      if (e.code == 'email-already-in-use') {
        setState(() => _emailTakenError = 'This email is already registered');
      } else {
        _showMessage(e.message ?? 'Registration failed');
      }
    } catch (e) {
      debugPrint('Registration error: $e');
      _showMessage('An unexpected error occurred');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );

  InputDecoration _decoration(String hint, {Widget? suffix}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppText.fieldHint,
      filled: true,
      fillColor: AppColors.inputFill,
      isDense: true,
      suffixIcon: suffix,
      suffixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      contentPadding: EdgeInsets.fromLTRB(
        18,
        17.125,
        suffix == null ? 18 : 6,
        17.125,
      ),
      border: _border(AppColors.border),
      enabledBorder: _border(AppColors.border),
      disabledBorder: _border(AppColors.border),
      focusedBorder: _border(AppColors.ink, 1.5),
      errorBorder: _border(AppColors.error, 1.5),
      focusedErrorBorder: _border(AppColors.error, 1.5),
      errorStyle: AppText.error,
      errorMaxLines: 2,
    );
  }

  Widget _field({
    required String label,
    required String hint,
    required TextEditingController controller,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
    bool obscure = false,
    Widget? suffix,
    String? forcedError,
    ValueChanged<String>? onChanged,
    TextInputAction? action,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.fieldLabel),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          enabled: !_isLoading,
          keyboardType: keyboardType,
          obscureText: obscure,
          textInputAction: action,
          forceErrorText: forcedError,
          onChanged: onChanged,
          validator: validator,
          decoration: _decoration(hint, suffix: suffix),
          style: AppText.fieldValue,
          cursorColor: AppColors.ink,
        ),
      ],
    );
  }

  void _navigateToLogin() {
    if (widget.onSignIn != null) {
      widget.onSignIn!();
      return;
    }
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => LoginView(authController: _authController),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        RegisterHeader(
                          onBack: _isLoading ? null : _navigateToLogin,
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const VenuePromoBanner(),
                              const SizedBox(height: 12),
                              Text(
                                'Create your account',
                                style: AppText.headline,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Send booking requests and follow them online.',
                                style: AppText.body,
                              ),
                              const SizedBox(height: 12),
                              ProfilePhotoRow(
                                photoPath: _photoPath,
                                photoBytes: _photoBytes,
                                isLoading: _isLoading,
                                onTap: _isLoading ? null : _handlePhotoTap,
                              ),
                              const SizedBox(height: 12),
                              Opacity(
                                opacity: _isLoading ? 0.6 : 1,
                                child: _buildFormFields(),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        _buildFooter(),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFormFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _field(
                label: 'First name',
                hint: 'First name',
                controller: _firstNameController,
                validator: _authController.validateRequired,
                action: TextInputAction.next,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _field(
                label: 'Last name',
                hint: 'Last name',
                controller: _lastNameController,
                validator: _authController.validateRequired,
                action: TextInputAction.next,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _field(
          label: 'Email',
          hint: 'name@example.com',
          controller: _emailController,
          validator: _authController.validateEmail,
          keyboardType: TextInputType.emailAddress,
          forcedError: _emailTakenError,
          action: TextInputAction.next,
          onChanged: (_) {
            if (_emailTakenError != null) {
              setState(() => _emailTakenError = null);
            }
          },
        ),
        const SizedBox(height: 12),
        _field(
          label: 'Password',
          hint: 'At least 6 characters',
          controller: _passwordController,
          validator: _authController.validatePassword,
          obscure: _obscurePassword,
          action: TextInputAction.done,
          suffix: IconButton(
            tooltip: _obscurePassword ? 'Show password' : 'Hide password',
            onPressed: _isLoading
                ? null
                : () => setState(() => _obscurePassword = !_obscurePassword),
            icon: Icon(
              _obscurePassword
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              size: 20,
              color: AppColors.muted,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
                padding: const EdgeInsets.symmetric(horizontal: 28),
                textStyle: AppText.button,
              ),
              onPressed: _isLoading ? null : _handleRegister,
              child: _isLoading
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.lime,
                            backgroundColor: Color(0x40FFFFFF),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text('Creating account', style: AppText.button),
                      ],
                    )
                  : Text('Create account', style: AppText.button),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 44,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Already have an account?', style: AppText.caption),
                const SizedBox(width: 6),
                InkWell(
                  onTap: _isLoading ? null : _navigateToLogin,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text('Sign in', style: AppText.link),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
