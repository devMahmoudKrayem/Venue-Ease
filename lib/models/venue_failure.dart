/// Typed venue data error returned by [VenueController] so views can
/// distinguish connectivity failures and other errors deterministically.
class VenueFailure implements Exception {
  static const String connectionErrorMessage =
      'Could not load venues. Check your connection and try again';

  final String code;
  final String message;

  const VenueFailure({
    required this.code,
    this.message = connectionErrorMessage,
  });

  const VenueFailure.network({
    this.code = 'network-error',
    this.message = connectionErrorMessage,
  });

  bool get isNetworkError => code == 'network-error';

  @override
  String toString() => 'VenueFailure($code): $message';
}
