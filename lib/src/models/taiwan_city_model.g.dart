// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'taiwan_city_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TaiwanCityModel _$TaiwanCityModelFromJson(Map<String, dynamic> json) =>
    TaiwanCityModel(
      townId: json['TOWNID'] as String,
      townCode: json['TOWNCODE'] as String,
      countyName: json['COUNTYNAME'] as String,
      countyEng: json['COUNTYENG'] as String,
      townName: json['TOWNNAME'] as String,
      townEng: json['TOWNENG'] as String,
      countyId: json['COUNTYID'] as String,
      countyCode: json['COUNTYCODE'] as String,
      zipCode: _stringToInt(json['ZIPCODE']),
      centerLongitude: _stringToDouble(json['CENTERLONGITUDE']),
      centerLatitude: _stringToDouble(json['CENTERLATITUDE']),
    );

Map<String, dynamic> _$TaiwanCityModelToJson(TaiwanCityModel instance) =>
    <String, dynamic>{
      'TOWNID': instance.townId,
      'TOWNCODE': instance.townCode,
      'COUNTYNAME': instance.countyName,
      'COUNTYENG': instance.countyEng,
      'TOWNNAME': instance.townName,
      'TOWNENG': instance.townEng,
      'COUNTYID': instance.countyId,
      'COUNTYCODE': instance.countyCode,
      'ZIPCODE': instance.zipCode,
      'CENTERLONGITUDE': instance.centerLongitude,
      'CENTERLATITUDE': instance.centerLatitude,
    };
