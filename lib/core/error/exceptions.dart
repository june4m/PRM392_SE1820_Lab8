/// Low-level exceptions thrown by the Data layer (data sources).
library;

/// Thrown when the remote API returns a non-success status code or is
/// unreachable.
class ServerException implements Exception {
  final String message;
  const ServerException([this.message = 'A server error occurred']);

  @override
  String toString() => 'ServerException: $message';
}

/// Thrown when reading from / writing to local storage fails.
class CacheException implements Exception {
  final String message;
  const CacheException([this.message = 'A cache error occurred']);

  @override
  String toString() => 'CacheException: $message';
}
