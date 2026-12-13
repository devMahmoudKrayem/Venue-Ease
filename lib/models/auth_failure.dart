/// Typed authentication error returned by [AuthController] so views can
/// distinguish invalid credentials, network outages, and other failures
/// deterministically.
class AuthFailure implements Exception {
  final String code;
  final String message;

  const AuthFailure({required this.code, required this.message});

  bool get isInvalidCredentials => code == 'invalid-credentials';
  bool get isNetworkError => code == 'network-error';

  @override
  String toString() => 'AuthFailure($code): $message';
}
