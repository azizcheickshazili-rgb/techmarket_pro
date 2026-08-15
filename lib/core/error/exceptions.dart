/// Exceptions "bas niveau" levées par les datasources (remote / local).
/// Elles sont capturées par les repositories et transformées en [Failure].
class ServerException implements Exception {
  const ServerException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;
}

class CacheException implements Exception {
  const CacheException(this.message);
  final String message;
}

class NetworkException implements Exception {
  const NetworkException(this.message);
  final String message;
}

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;
}

class UnauthorizedException implements Exception {
  const UnauthorizedException(this.message);
  final String message;
}
