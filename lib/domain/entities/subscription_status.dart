import 'package:equatable/equatable.dart';

/// Domain entity representing route subscription status
class SubscriptionStatus extends Equatable {
  final String routeNo;
  final String status;
  final DateTime timestamp;
  final String? message;

  const SubscriptionStatus({
    required this.routeNo,
    required this.status,
    required this.timestamp,
    this.message,
  });

  @override
  List<Object?> get props => [routeNo, status, timestamp, message];

  /// Check if subscription is active
  bool get isSubscribed => status == 'subscribed' || status == 'active';

  /// Check if subscription failed
  bool get isFailed => status == 'failed' || status == 'error';

  /// Check if subscription is pending
  bool get isPending => status == 'pending' || status == 'subscribing';

  /// Create a copy with updated fields
  SubscriptionStatus copyWith({
    String? routeNo,
    String? status,
    DateTime? timestamp,
    String? message,
  }) {
    return SubscriptionStatus(
      routeNo: routeNo ?? this.routeNo,
      status: status ?? this.status,
      timestamp: timestamp ?? this.timestamp,
      message: message ?? this.message,
    );
  }

  /// Create subscribed status
  factory SubscriptionStatus.subscribed({
    required String routeNo,
    String? message,
  }) {
    return SubscriptionStatus(
      routeNo: routeNo,
      status: 'subscribed',
      timestamp: DateTime.now(),
      message: message ?? 'Successfully subscribed to route $routeNo',
    );
  }

  /// Create failed status
  factory SubscriptionStatus.failed({
    required String routeNo,
    String? message,
  }) {
    return SubscriptionStatus(
      routeNo: routeNo,
      status: 'failed',
      timestamp: DateTime.now(),
      message: message ?? 'Failed to subscribe to route $routeNo',
    );
  }

  /// Create pending status
  factory SubscriptionStatus.pending({
    required String routeNo,
    String? message,
  }) {
    return SubscriptionStatus(
      routeNo: routeNo,
      status: 'pending',
      timestamp: DateTime.now(),
      message: message ?? 'Subscribing to route $routeNo...',
    );
  }
}
