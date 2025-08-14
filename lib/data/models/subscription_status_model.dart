import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/subscription_status.dart';

part 'subscription_status_model.g.dart';

/// Data model for subscription status with JSON serialization
@JsonSerializable()
class SubscriptionStatusModel extends SubscriptionStatus {
  const SubscriptionStatusModel({
    required String routeNo,
    required String status,
    required DateTime timestamp,
    String? message,
  }) : super(
          routeNo: routeNo,
          status: status,
          timestamp: timestamp,
          message: message,
        );

  /// Create from JSON
  factory SubscriptionStatusModel.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionStatusModelFromJson(json);

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$SubscriptionStatusModelToJson(this);

  /// Create from domain entity
  factory SubscriptionStatusModel.fromDomain(SubscriptionStatus status) {
    return SubscriptionStatusModel(
      routeNo: status.routeNo,
      status: status.status,
      timestamp: status.timestamp,
      message: status.message,
    );
  }

  /// Convert to domain entity
  SubscriptionStatus toDomain() {
    return SubscriptionStatus(
      routeNo: routeNo,
      status: status,
      timestamp: timestamp,
      message: message,
    );
  }
}
