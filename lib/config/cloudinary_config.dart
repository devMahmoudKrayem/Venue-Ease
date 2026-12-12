/// Cloudinary settings. Only an *unsigned upload preset* is used; never put an
/// API secret in client code.
///
/// Provide real values at build time:
/// `flutter run --dart-define=CLOUDINARY_CLOUD_NAME=xxx --dart-define=CLOUDINARY_UPLOAD_PRESET=yyy`
class CloudinaryConfig {
  static const String cloudName = String.fromEnvironment(
    'CLOUDINARY_CLOUD_NAME',
    defaultValue: 'YOUR_CLOUD_NAME',
  );
  static const String uploadPreset = String.fromEnvironment(
    'CLOUDINARY_UPLOAD_PRESET',
    defaultValue: 'YOUR_UNSIGNED_UPLOAD_PRESET',
  );
  static const String profilePhotosFolder = 'venue_ease/profile_photos';

  static bool get isConfigured =>
      cloudName.isNotEmpty &&
      cloudName != 'YOUR_CLOUD_NAME' &&
      uploadPreset.isNotEmpty &&
      uploadPreset != 'YOUR_UNSIGNED_UPLOAD_PRESET';
}
