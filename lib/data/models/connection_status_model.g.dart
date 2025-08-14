// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connection_status_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConnectionStatusModel _$ConnectionStatusModelFromJson(
        Map<String, dynamic> json) =>
    ConnectionStatusModel(
      isConnected: json['isConnected'] as bool,
      message: json['message'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      availableRoutes: (json['availableRoutes'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      activeRoutes: (json['activeRoutes'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      newRoute: json['newRoute'] as String?,
      inactiveRoute: json['inactiveRoute'] as String?,
    );

Map<String, dynamic> _$ConnectionStatusModelToJson(
        ConnectionStatusModel instance) =>
    <String, dynamic>{
      'isConnected': instance.isConnected,
      'message': instance.message,
      'timestamp': instance.timestamp.toIso8601String(),
      'availableRoutes': instance.availableRoutes,
      'activeRoutes': instance.activeRoutes,
      'newRoute': instance.newRoute,
      'inactiveRoute': instance.inactiveRoute,
    };
