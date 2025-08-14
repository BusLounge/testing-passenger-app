// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'driver_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DriverModel _$DriverModelFromJson(Map<String, dynamic> json) => DriverModel(
      id: json['id'] as String,
      name: json['name'] as String,
      routeNo: json['routeNo'] as String,
      currentLocation: DriverModel._routeLocationFromJson(
          json['currentLocation'] as Map<String, dynamic>?),
      lastSeenAt: json['lastSeenAt'] == null
          ? null
          : DateTime.parse(json['lastSeenAt'] as String),
      isOnline: json['isOnline'] as bool? ?? false,
      speed: (json['speed'] as num?)?.toDouble(),
      heading: (json['heading'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$DriverModelToJson(DriverModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'routeNo': instance.routeNo,
      'lastSeenAt': instance.lastSeenAt?.toIso8601String(),
      'isOnline': instance.isOnline,
      'speed': instance.speed,
      'heading': instance.heading,
      'currentLocation':
          DriverModel._routeLocationToJson(instance.currentLocation),
    };
