// Cloudinary Product Environment settings (Unsigned Upload Preset only).
// Never put a Cloudinary API Secret in client-side code; values can still be
// overridden at build time with --dart-define=CLOUDINARY_CLOUD_NAME=... and
// --dart-define=CLOUDINARY_UPLOAD_PRESET=...
class CloudinaryConfig {
  static const String cloudName = String.fromEnvironment(
    'CLOUDINARY_CLOUD_NAME',
    defaultValue: 'dkirz5ucj',
  );
  static const String uploadPreset = String.fromEnvironment(
    'CLOUDINARY_UPLOAD_PRESET',
    defaultValue: 'venue_ease_unsigned',
  );
  static const String profilePhotosFolder = 'venue_ease/profile_photos';

  static bool get isConfigured =>
      cloudName.isNotEmpty &&
      cloudName != 'YOUR_CLOUD_NAME' &&
      uploadPreset.isNotEmpty &&
      uploadPreset != 'YOUR_UNSIGNED_UPLOAD_PRESET';
}
