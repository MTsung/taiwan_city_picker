import 'package:flutter/material.dart';
import 'package:taiwan_city_picker/src/data_service.dart';
import 'package:taiwan_city_picker/src/models/taiwan_city_model.dart';
import 'package:taiwan_city_picker/src/models/selected_county.dart';
import 'package:taiwan_city_picker/src/models/selected_district.dart';

/// 台灣縣市選擇器 Controller
/// Taiwan City Picker Controller
class TaiwanCityPickerController extends ChangeNotifier {
  /// Data Service
  final DataService _dataService = DataService();

  /// 顯示縣市列表
  /// Display county list
  List<TaiwanCityModel> _counties = [];

  /// 顯示地區列表
  /// Display district list
  List<TaiwanCityModel> _districts = [];

  /// 目前選擇的縣市 Model
  /// Currently selected county model
  TaiwanCityModel? _selectedCounty;

  /// 目前選擇的地區 Model
  /// Currently selected district model
  TaiwanCityModel? _selectedDistrict;

  /// 目前選擇的縣市 Model
  /// Currently selected county model (simplified)
  SelectedCounty? _selectedCountyModel;

  /// 目前選擇的地區 Model
  /// Currently selected district model (simplified)
  SelectedDistrict? _selectedDistrictModel;

  /// 取得縣市列表
  /// Get county list
  List<TaiwanCityModel> get counties => _counties;

  /// 取得地區列表
  /// Get district list
  List<TaiwanCityModel> get districts => _districts;

  /// 取得目前選擇的縣市（完整資料）
  /// Get currently selected county (full data)
  TaiwanCityModel? get selectedCounty => _selectedCounty;

  /// 取得目前選擇的地區（完整資料）
  /// Get currently selected district (full data)
  TaiwanCityModel? get selectedDistrict => _selectedDistrict;

  /// 取得目前選擇的縣市（簡化 Model）
  /// Get currently selected county (simplified model)
  SelectedCounty? get selectedCountyModel => _selectedCountyModel;

  /// 取得目前選擇的地區（簡化 Model）
  /// Get currently selected district (simplified model)
  SelectedDistrict? get selectedDistrictModel => _selectedDistrictModel;

  TaiwanCityPickerController();

  /// 載入縣市資料
  /// Load county data
  ///
  /// 根據指定的篩選條件載入縣市列表
  /// Load county list based on specified filter conditions
  ///
  /// - [whitelistCountyCode] 縣市代碼白名單 / County code whitelist
  /// - [blacklistCountyCode] 縣市代碼黑名單 / County code blacklist
  /// - [whitelistZipCode] 郵遞區號白名單 / Zip code whitelist
  /// - [blacklistZipCode] 郵遞區號黑名單 / Zip code blacklist
  /// - [lat] 參考點緯度（用於距離排序）/ Reference point latitude (for distance sorting)
  /// - [lng] 參考點經度（用於距離排序）/ Reference point longitude (for distance sorting)
  /// - [stdWord] 是否使用標準字（true: 臺，false: 台），預設 true / Whether to use standard characters (true: 臺, false: 台), default true
  void loadCounty({
    List<String>? whitelistCountyCode,
    List<String>? blacklistCountyCode,
    List<int>? whitelistZipCode,
    List<int>? blacklistZipCode,
    double? lat,
    double? lng,
    bool stdWord = true,
  }) {
    _counties = _dataService.getCityList(
      whitelistCountyCode: whitelistCountyCode,
      blacklistCountyCode: blacklistCountyCode,
      whitelistZipCode: whitelistZipCode,
      blacklistZipCode: blacklistZipCode,
      lat: lat,
      lng: lng,
      stdWord: stdWord,
    );

    notifyListeners();
  }

  /// 選擇縣市
  /// Select county
  ///
  /// 設定選擇的縣市、載入該縣市的地區列表
  /// Set selected county and load district list for that county
  ///
  /// - [county] 要選擇的縣市，null 清除選擇 / County to select, null to clear selection
  /// - [whitelistZipCode] 地區篩選用的郵遞區號白名單 / Zip code whitelist for district filtering
  /// - [blacklistZipCode] 地區篩選用的郵遞區號黑名單 / Zip code blacklist for district filtering
  /// - [lat] 參考點緯度（用於地區距離排序）/ Reference point latitude (for district distance sorting)
  /// - [lng] 參考點經度（用於地區距離排序）/ Reference point longitude (for district distance sorting)
  /// - [stdWord] 是否使用標準字（true: 臺，false: 台），預設 true / Whether to use standard characters (true: 臺, false: 台), default true
  void selectCounty(
    TaiwanCityModel? county, {
    List<int>? whitelistZipCode,
    List<int>? blacklistZipCode,
    double? lat,
    double? lng,
    bool stdWord = true,
  }) {
    _selectedCounty = null;
    _selectedCountyModel = null;
    _selectedDistrict = null;
    _selectedDistrictModel = null;
    _districts = [];

    if (county != null) {
      _selectedCounty = county;
      _selectedCountyModel = SelectedCounty(
        name: county.countyName,
        code: county.countyCode,
        id: county.countyId,
      );

      _districts = _dataService.getDistrictList(
        county.countyId,
        whitelistZipCode: whitelistZipCode,
        blacklistZipCode: blacklistZipCode,
        lat: lat,
        lng: lng,
        stdWord: stdWord,
      );
    }

    notifyListeners();
  }

  /// 設定選擇的地區
  /// Set selected district
  ///
  /// - [district] 要選擇的地區，null 清除選擇 / District to select, null to clear selection
  /// - [stdWord] 是否使用標準字（true: 臺，false: 台），預設 true / Whether to use standard characters (true: 臺, false: 台), default true
  void selectDistrict(TaiwanCityModel? district, {bool stdWord = true}) {
    _selectedDistrict = null;
    _selectedDistrictModel = null;

    if (district != null) {
      _selectedDistrict = stdWord
          ? district
          : DataService().convertTaiModel(district);
      _selectedDistrictModel = SelectedDistrict(
        name: district.townName,
        code: district.townCode,
        id: district.townId,
        zipCode: district.zipCode,
      );
    }

    notifyListeners();
  }

  /// 清除縣市和地區選擇
  /// Clear county and district selection
  void reset() {
    selectCounty(null);
    notifyListeners();
  }

  /// 根據指定的縣市代碼找到對應的縣市並選擇
  /// Find and select county by specified county code
  ///
  /// - [countyCode] 縣市代碼（example: 63000、65000）/ County code (example: 63000, 65000)
  /// - [stdWord] 是否使用標準字（true: 臺，false: 台），預設 true / Whether to use standard characters (true: 臺, false: 台), default true
  void setCountyCode(String countyCode, {bool stdWord = true}) {
    if (_counties.isEmpty) {
      loadCounty(stdWord: stdWord);
    }

    final county = _counties
        .where((c) => c.countyCode == countyCode)
        .firstOrNull;
    if (county != null) {
      selectCounty(county, stdWord: stdWord);
    }
  }

  /// 根據指定的郵遞區號找到對應的地區，並自動選擇其所屬的縣市
  /// Find district by specified zip code and automatically select its county
  ///
  /// - [zipCode] 郵遞區號（example: 100、220）/ Zip code (example: 100, 220)
  /// - [stdWord] 是否使用標準字（true: 臺，false: 台），預設 true / Whether to use standard characters (true: 臺, false: 台), default true
  void setZipCode(int zipCode, {bool stdWord = true}) {
    final allData = _dataService.loadData();
    final targetDistrict = allData
        .where((item) => item.zipCode == zipCode)
        .firstOrNull;

    if (targetDistrict != null) {
      setCountyCode(targetDistrict.countyCode, stdWord: stdWord);
      selectDistrict(targetDistrict, stdWord: stdWord);
    }
  }
}
