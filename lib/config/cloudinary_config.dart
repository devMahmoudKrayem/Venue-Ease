// Paste your Cloudinary values below (Dashboard -> Settings -> Upload ->
// Upload presets -> an *Unsigned* preset), or pass them with --dart-define.
// Never put the API secret in client code:
//   flutter run --dart-define=CLOUDINARY_CLOUD_NAME=xxx --dart-define=CLOUDINARY_UPLOAD_PRESET=yyy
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
