// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'route_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RouteModel _$RouteModelFromJson(Map<String, dynamic> json) => RouteModel(
      number: json['number'] as String,
      name: json['name'] as String?,
      description: json['description'] as String?,
      drivers: json['drivers'] == null
          ? const []
          : RouteModel._driversFromJson(json['drivers'] as List?),
      isActive: json['isActive'] as bool? ?? false,
      lastUpdated: json['lastUpdated'] == null
          ? null
          : DateTime.parse(json['lastUpdated'] as String),
    );

Map<String, dynamic> _$RouteModelToJson(RouteModel instance) =>
    <String, dynamic>{
      'number': instance.number,
      'name': instance.name,
      'description': instance.description,
      'isActive': instance.isActive,
      'lastUpdated': instance.lastUpdated?.toIso8601String(),
      'drivers': RouteModel._driversToJson(instance.drivers),
    };
