import 'user_model.dart';

/// Outcome of customer registration. [photoUploadError] is non-null when the
/// account was created but the profile photo could not be uploaded.
class RegistrationResult {
  final UserModel user;
  final String? photoUploadError;

  const RegistrationResult({required this.user, this.photoUploadError});

  bool get photoUploaded => photoUploadError == null;
}
