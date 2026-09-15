class ServerException implements Exception {
  final String message;
  final int? statusCode;
  ServerException(this.message, {this.statusCode});
}

class CacheException implements Exception {
  final String message;
  CacheException([this.message = 'Cache exception']);
}

class LocationPermissionException implements Exception {
  final String message;
  LocationPermissionException([this.message = 'Location permission denied']);
}

class AuthException implements Exception {
  final String message;
  AuthException([this.message = 'Auth exception']);
}
