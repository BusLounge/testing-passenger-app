import 'package:equatable/equatable.dart';

/// Base class for all failures in the application
abstract class Failure extends Equatable {
  final String message;
  final String? code;

  const Failure(this.message, {this.code});

  @override
  List<Object?> get props => [message, code];

  @override
  String toString() =>
      'Failure: $message${code != null ? ' (Code: $code)' : ''}';
}

/// Failure when server communication fails
class ServerFailure extends Failure {
  const ServerFailure(String message, {String? code})
      : super(message, code: code);
}

/// Failure when there are connection issues
class ConnectionFailure extends Failure {
  const ConnectionFailure(String message, {String? code})
      : super(message, code: code);
}

/// Failure when WebSocket operations fail
class WebSocketFailure extends Failure {
  const WebSocketFailure(String message, {String? code})
      : super(message, code: code);
}

/// Failure when route subscription fails
class SubscriptionFailure extends Failure {
  const SubscriptionFailure(String message, {String? code})
      : super(message, code: code);
}

/// Failure when data parsing/validation fails
class DataFailure extends Failure {
  const DataFailure(String message, {String? code})
      : super(message, code: code);
}

/// Failure when network connectivity is lost
class NetworkFailure extends Failure {
  const NetworkFailure(String message, {String? code})
      : super(message, code: code);
}

/// Failure when operations timeout
class TimeoutFailure extends Failure {
  const TimeoutFailure(String message, {String? code})
      : super(message, code: code);
}

/// General failure for unexpected errors
class UnknownFailure extends Failure {
  const UnknownFailure(String message, {String? code})
      : super(message, code: code);
}
