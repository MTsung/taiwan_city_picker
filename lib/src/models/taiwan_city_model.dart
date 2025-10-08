import 'package:json_annotation/json_annotation.dart';

part 'taiwan_city_model.g.dart';

/// 台灣縣市資料 Model
/// Taiwan city data model
@JsonSerializable()
class TaiwanCityModel {
  /// 鄉鎮市區 ID（example: A01、F01）
  @JsonKey(name: 'TOWNID')
  final String townId;

  /// 鄉鎮市區代碼（example: 63000010、65000010）
  @JsonKey(name: 'TOWNCODE')
  final String townCode;

  /// 縣市中文名稱（example: 臺北市、新北市）
  @JsonKey(name: 'COUNTYNAME')
  final String countyName;

  /// 縣市英文名稱（example: Taipei City、New Taipei City）
  @JsonKey(name: 'COUNTYENG')
  final String countyEng;

  /// 鄉鎮市區中文名稱（example: 中正區、板橋區）
  @JsonKey(name: 'TOWNNAME')
  final String townName;

  /// 鄉鎮市區英文名稱（example: Zhongzheng District、Banqiao District）
  @JsonKey(name: 'TOWNENG')
  final String townEng;

  /// 縣市 ID（example: A、F）
  @JsonKey(name: 'COUNTYID')
  final String countyId;

  /// 縣市代碼（example: 63000、65000）
  @JsonKey(name: 'COUNTYCODE')
  final String countyCode;

  /// 郵遞區號（example: 100、220）
  @JsonKey(name: 'ZIPCODE', fromJson: _stringToInt)
  final int zipCode;

  /// 中心點經度
  @JsonKey(name: 'CENTERLONGITUDE', fromJson: _stringToDouble)
  final double centerLongitude;

  /// 中心點緯度
  @JsonKey(name: 'CENTERLATITUDE', fromJson: _stringToDouble)
  final double centerLatitude;

  const TaiwanCityModel({
    required this.townId,
    required this.townCode,
    required this.countyName,
    required this.countyEng,
    required this.townName,
    required this.townEng,
    required this.countyId,
    required this.countyCode,
    required this.zipCode,
    required this.centerLongitude,
    required this.centerLatitude,
  });

  /// 從 JSON 建立物件
  factory TaiwanCityModel.fromJson(Map<String, dynamic> json) =>
      _$TaiwanCityModelFromJson(json);

  /// 轉換為 JSON
  Map<String, dynamic> toJson() => _$TaiwanCityModelToJson(this);

  /// 建立一個新的 TaiwanCityModel，可選擇覆蓋某些變數
  TaiwanCityModel copyWith({
    String? townId,
    String? townCode,
    String? countyName,
    String? countyEng,
    String? townName,
    String? townEng,
    String? countyId,
    String? countyCode,
    int? zipCode,
    double? centerLongitude,
    double? centerLatitude,
  }) {
    return TaiwanCityModel(
      townId: townId ?? this.townId,
      townCode: townCode ?? this.townCode,
      countyName: countyName ?? this.countyName,
      countyEng: countyEng ?? this.countyEng,
      townName: townName ?? this.townName,
      townEng: townEng ?? this.townEng,
      countyId: countyId ?? this.countyId,
      countyCode: countyCode ?? this.countyCode,
      zipCode: zipCode ?? this.zipCode,
      centerLongitude: centerLongitude ?? this.centerLongitude,
      centerLatitude: centerLatitude ?? this.centerLatitude,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    if (other is! TaiwanCityModel) return false;

    return zipCode == other.zipCode;
  }

  @override
  int get hashCode => Object.hash(countyId, zipCode);
}

int _stringToInt(dynamic value) {
  if (value is int) return value;
  if (value is String) return int.parse(value);
  throw ArgumentError('Cannot convert $value to int');
}

double _stringToDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.parse(value);
  throw ArgumentError('Cannot convert $value to double');
}
