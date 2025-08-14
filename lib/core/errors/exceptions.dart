/// Base class for all custom exceptions in the application
abstract class AppException implements Exception {
  final String message;
  final String? code;

  const AppException(this.message, {this.code});

  @override
  String toString() =>
      'AppException: $message${code != null ? ' (Code: $code)' : ''}';
}

/// Exception thrown when server communication fails
class ServerException extends AppException {
  const ServerException(String message, {String? code})
      : super(message, code: code);
}

/// Exception thrown when there are connection issues
class ConnectionException extends AppException {
  const ConnectionException(String message, {String? code})
      : super(message, code: code);
}

/// Exception thrown when WebSocket operations fail
class WebSocketException extends AppException {
  const WebSocketException(String message, {String? code})
      : super(message, code: code);
}

/// Exception thrown when route subscription fails
class SubscriptionException extends AppException {
  const SubscriptionException(String message, {String? code})
      : super(message, code: code);
}

/// Exception thrown when data parsing/validation fails
class DataException extends AppException {
  const DataException(String message, {String? code})
      : super(message, code: code);
}

/// Exception thrown when network connectivity is lost
class NetworkException extends AppException {
  const NetworkException(String message, {String? code})
      : super(message, code: code);
}

/// Exception thrown when operations timeout
class TimeoutException extends AppException {
  const TimeoutException(String message, {String? code})
      : super(message, code: code);
}
