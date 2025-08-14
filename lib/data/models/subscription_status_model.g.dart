// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_status_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubscriptionStatusModel _$SubscriptionStatusModelFromJson(
        Map<String, dynamic> json) =>
    SubscriptionStatusModel(
      routeNo: json['routeNo'] as String,
      status: json['status'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      message: json['message'] as String?,
    );

Map<String, dynamic> _$SubscriptionStatusModelToJson(
        SubscriptionStatusModel instance) =>
    <String, dynamic>{
      'routeNo': instance.routeNo,
      'status': instance.status,
      'timestamp': instance.timestamp.toIso8601String(),
      'message': instance.message,
    };
