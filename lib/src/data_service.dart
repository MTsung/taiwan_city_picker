import 'dart:math' as math;
import 'package:taiwan_city_picker/src/models/taiwan_city_model.dart';
import 'package:taiwan_city_picker/src/data/data_json.dart';

/// 提供台灣縣市資料的載入、篩選、排序等功能
/// 使用單例模式確保資料只載入一次
class DataService {
  /// 單例
  static final DataService _singleton = DataService._init();
  factory DataService() => _singleton;
  DataService._init();

  /// 已載入的縣市資料
  List<TaiwanCityModel>? _cityData;

  /// 第一次呼叫時從 DataJson 載入資料，預設使用郵遞區號排序
  /// 第二次呼叫會直接返回已載入的資料
  List<TaiwanCityModel> loadData() {
    if (_cityData != null) return _cityData!.toList();

    final List<TaiwanCityModel> data = DataJson.getAllCities();
    data.sort((a, b) => a.zipCode.compareTo(b.zipCode));

    return _cityData = data;
  }

  /// 取得縣市列表
  ///
  /// 根據指定的篩選條件和排序方式取得縣市列表
  ///
  /// - [whitelistCountyCode] 縣市代碼白名單
  /// - [blacklistCountyCode] 縣市代碼黑名單
  /// - [whitelistZipCode] 郵遞區號白名單
  /// - [blacklistZipCode] 郵遞區號黑名單
  /// - [lat] 緯度（用於距離排序）
  /// - [lng] 經度（用於距離排序）
  /// - [stdWord] 是否使用標準字（true: 臺，false: 台），預設 true
  List<TaiwanCityModel> getCityList({
    List<String>? whitelistCountyCode,
    List<String>? blacklistCountyCode,
    List<int>? whitelistZipCode,
    List<int>? blacklistZipCode,
    double? lat,
    double? lng,
    bool stdWord = true,
  }) {
    List<TaiwanCityModel> allData = loadData();

    if (lat != null && lng != null) {
      allData.sort(_createDistanceComparator(lat, lng));
    }

    List<TaiwanCityModel> filterZipCode = allData.where((TaiwanCityModel item) {
      if (whitelistZipCode != null &&
          !whitelistZipCode.contains(item.zipCode)) {
        return false;
      }

      if (blacklistZipCode != null && blacklistZipCode.contains(item.zipCode)) {
        return false;
      }

      return true;
    }).toList();

    final Map<String, TaiwanCityModel> uniqueCounty = {};
    for (final item in filterZipCode) {
      uniqueCounty[item.countyId] = item;
    }

    List<TaiwanCityModel> result = uniqueCounty.values.toList();

    List<TaiwanCityModel> filteredCounty = result.where((TaiwanCityModel item) {
      if (whitelistCountyCode != null &&
          !whitelistCountyCode.contains(item.countyCode)) {
        return false;
      }

      if (blacklistCountyCode != null &&
          blacklistCountyCode.contains(item.countyCode)) {
        return false;
      }

      return true;
    }).toList();

    if (stdWord) return filteredCounty;

    return filteredCounty.map((item) => convertTaiModel(item)).toList();
  }

  /// 取得指定縣市的地區列表
  ///
  /// 根據縣市 ID 取得該縣市下的所有鄉鎮市區
  ///
  /// - [countyId] 縣市 ID（example: A、F）
  /// - [whitelistZipCode] 郵遞區號白名單
  /// - [blacklistZipCode] 郵遞區號黑名單
  /// - [lat] 參考點緯度（用於距離排序）
  /// - [lng] 參考點經度（用於距離排序）
  /// - [stdWord] 是否使用標準字（true: 臺，false: 台），預設 true
  ///
  /// Return: 指定縣市的地區列表
  List<TaiwanCityModel> getDistrictList(
    String countyId, {
    List<int>? whitelistZipCode,
    List<int>? blacklistZipCode,
    double? lat,
    double? lng,
    bool stdWord = true,
  }) {
    final allData = loadData();

    if (lat != null && lng != null) {
      allData.sort(_createDistanceComparator(lat, lng));
    }

    List<TaiwanCityModel> districts = allData
        .where((item) => item.countyId == countyId)
        .toList();

    List<TaiwanCityModel> filteredDistricts = districts.where((item) {
      if (whitelistZipCode != null &&
          !whitelistZipCode.contains(item.zipCode)) {
        return false;
      }

      if (blacklistZipCode != null && blacklistZipCode.contains(item.zipCode)) {
        return false;
      }

      return true;
    }).toList();

    if (stdWord) return filteredDistricts;

    return filteredDistricts.map((item) => convertTaiModel(item)).toList();
  }

  /// 將「臺」的 Model 轉換為「台」的 Molel
  TaiwanCityModel convertTaiModel(TaiwanCityModel t) => t.copyWith(
    countyName: _replaceTai(t.countyName),
    townName: _replaceTai(t.townName),
  );

  /// 將「臺」字替換為「台」異體字
  String _replaceTai(String text) => text.replaceAll('臺', '台');

  /// 計算兩點間的距離
  ///
  /// 使用 Dart 內建的 Point.distanceTo 方法計算
  /// NOTE：僅計算直線距離，不考慮地球弧度
  ///
  /// - [lat1] 第一個點的緯度
  /// - [lng1] 第一個點的經度
  /// - [lat2] 第二個點的緯度
  /// - [lng2] 第二個點的經度
  double _calculateDistance(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    final point1 = math.Point<double>(lat1, lng1);
    final point2 = math.Point<double>(lat2, lng2);
    return point1.distanceTo(point2);
  }

  int Function(TaiwanCityModel, TaiwanCityModel) _createDistanceComparator(
    double lat,
    double lng,
  ) {
    return (TaiwanCityModel a, TaiwanCityModel b) {
      final distanceA = _calculateDistance(
        lat,
        lng,
        a.centerLatitude,
        a.centerLongitude,
      );
      final distanceB = _calculateDistance(
        lat,
        lng,
        b.centerLatitude,
        b.centerLongitude,
      );
      return distanceA.compareTo(distanceB);
    };
  }
}
