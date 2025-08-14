// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'route_location_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RouteLocationModel _$RouteLocationModelFromJson(Map<String, dynamic> json) =>
    RouteLocationModel(
      routeNo: json['routeNo'] as String,
      driverId: json['driverId'] as String,
      driverName: json['driverName'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
      messageType: json['messageType'] as String?,
      speed: (json['speed'] as num?)?.toDouble(),
      heading: (json['heading'] as num?)?.toDouble(),
      accuracy: (json['accuracy'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$RouteLocationModelToJson(RouteLocationModel instance) =>
    <String, dynamic>{
      'routeNo': instance.routeNo,
      'driverId': instance.driverId,
      'driverName': instance.driverName,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'timestamp': instance.timestamp.toIso8601String(),
      'messageType': instance.messageType,
      'speed': instance.speed,
      'heading': instance.heading,
      'accuracy': instance.accuracy,
    };
