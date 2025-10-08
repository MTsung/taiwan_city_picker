import 'package:flutter/material.dart';
import 'package:taiwan_city_picker/src/taiwan_city_picker_controller.dart';
import 'package:taiwan_city_picker/src/models/taiwan_city_model.dart';
import 'package:taiwan_city_picker/src/models/selected_county.dart';
import 'package:taiwan_city_picker/src/models/selected_district.dart';
import 'package:taiwan_city_picker/src/enums/change_type.dart';
import 'package:taiwan_city_picker/src/enums/layout_direction.dart';
import 'package:taiwan_city_picker/src/enums/language.dart';

/// 自訂縣市選擇的 UI
/// Custom UI for county selection
///
/// - [context] BuildContext
/// - [counties] 縣市列表 / County list
/// - [selectedCounty] 目前選擇的縣市 / Currently selected county
/// - [onCountySelected] 縣市選擇 Callback function / County selection callback function
/// - [hintText] 提示文字 / Hint text
typedef CountyBuilder =
    Widget Function(
      BuildContext context,
      List<TaiwanCityModel> counties,
      TaiwanCityModel? selectedCounty,
      void Function(TaiwanCityModel?) onCountySelected,
      String hintText,
    );

/// 自訂地區選擇的 UI
/// Custom UI for district selection
///
/// - [context] BuildContext
/// - [districts] 地區列表 / District list
/// - [selectedDistrict] 目前選擇的地區 / Currently selected district
/// - [onDistrictSelected] 地區選擇 Callback function（可能為 null）/ District selection callback function (may be null)
/// - [hintText] 提示文字 / Hint text
/// - [enabled] 是否啟用 / Whether enabled
typedef DistrictBuilder =
    Widget Function(
      BuildContext context,
      List<TaiwanCityModel> districts,
      TaiwanCityModel? selectedDistrict,
      void Function(TaiwanCityModel?)? onDistrictSelected,
      String hintText,
      bool enabled,
    );

/// 自訂整體 Layout
/// Custom overall layout
///
/// - [context] BuildContext
/// - [countyWidget] 縣市選擇器 Widget / County picker widget
/// - [districtWidget] 地區選擇器 Widget / District picker widget
typedef LayoutBuilder =
    Widget Function(
      BuildContext context,
      Widget countyWidget,
      Widget districtWidget,
    );

class TaiwanCityPicker extends StatefulWidget {
  const TaiwanCityPicker({
    super.key,
    this.controller,
    this.onChange,
    this.countyHint,
    this.districtHint,
    this.layoutDirection = LayoutDirection.horizontal,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.mainAxisSize = MainAxisSize.max,
    this.spacing = 12.0,
    this.border,
    this.searchable = false,
    this.menuHeight = 200.0,
    this.latitude,
    this.longitude,
    this.whitelistCountyCode,
    this.blacklistCountyCode,
    this.whitelistZipCode,
    this.blacklistZipCode,
    this.stdWord = true,
    this.defaultCountyCode,
    this.defaultZipCode,
    this.language = Language.zhTW,
    this.showZipCode = false,
    this.countyBuilder,
    this.districtBuilder,
    this.layoutBuilder,
    this.onlyCounty = false,
  });

  final TaiwanCityPickerController? controller;

  /// 選擇變更 Callback function
  /// Selection change callback function
  final void Function(
    ChangeType changeType,
    SelectedCounty? county,
    SelectedDistrict? district,
  )?
  onChange;

  /// 縣市選擇器的提示文字
  /// Hint text for county picker
  final String? countyHint;

  /// 地區選擇器的提示文字
  /// Hint text for district picker
  final String? districtHint;

  /// Layout 方向
  /// Layout direction
  final LayoutDirection layoutDirection;

  final MainAxisAlignment mainAxisAlignment;

  final CrossAxisAlignment crossAxisAlignment;

  final MainAxisSize mainAxisSize;

  /// 縣市和地區選擇器之間的間距
  /// Spacing between county and district pickers
  final double spacing;

  /// 輸入框邊框樣式
  /// Input field border style
  final InputBorder? border;

  /// 是否啟用搜尋功能
  /// Whether to enable search functionality
  final bool searchable;

  /// 下拉選單的最大高度
  /// Maximum height of dropdown menu
  final double menuHeight;

  /// 參考點緯度（用於距離排序）
  /// Reference point latitude (for distance sorting)
  final double? latitude;

  /// 參考點經度（用於距離排序）
  /// Reference point longitude (for distance sorting)
  final double? longitude;

  /// 縣市代碼白名單
  /// County code whitelist
  final List<String>? whitelistCountyCode;

  /// 縣市代碼黑名單
  /// County code blacklist
  final List<String>? blacklistCountyCode;

  /// 郵遞區號白名單
  /// Zip code whitelist
  final List<int>? whitelistZipCode;

  /// 郵遞區號黑名單
  /// Zip code blacklist
  final List<int>? blacklistZipCode;

  /// 是否使用標準字（true: 臺，false: 台）
  /// Whether to use standard characters (true: 臺, false: 台)
  final bool stdWord;

  /// 預設選擇的縣市代碼
  /// Default selected county code
  final String? defaultCountyCode;

  /// 預設選擇的郵遞區號
  /// Default selected zip code
  final int? defaultZipCode;

  /// 顯示語言
  /// Display language
  final Language language;

  /// 是否在地區名稱前顯示郵遞區號
  /// Whether to show zip code before district name
  final bool showZipCode;

  /// 自訂縣市選擇器
  /// Custom county picker
  final CountyBuilder? countyBuilder;

  /// 自訂地區選擇器
  /// Custom district picker
  final DistrictBuilder? districtBuilder;

  /// 自訂整體 Layout
  /// Custom overall layout
  final LayoutBuilder? layoutBuilder;

  /// 只顯示縣市選擇器
  /// Show only county picker
  final bool onlyCounty;

  @override
  State<TaiwanCityPicker> createState() => _TaiwanCityPickerState();
}

class _TaiwanCityPickerState extends State<TaiwanCityPicker> {
  late TaiwanCityPickerController _controller;

  String get _countyHint =>
      widget.countyHint ??
      (widget.language.isEnglish ? 'Select County' : '請選擇縣市');

  String get _districtHint =>
      widget.districtHint ??
      (widget.language.isEnglish ? 'Select District' : '請選擇地區');

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TaiwanCityPickerController();
    _controller.addListener(_onControllerChanged);
    _initializeData();
  }

  void _initializeData() {
    _controller.loadCounty(
      whitelistCountyCode: widget.whitelistCountyCode,
      blacklistCountyCode: widget.blacklistCountyCode,
      whitelistZipCode: widget.whitelistZipCode,
      blacklistZipCode: widget.blacklistZipCode,
      lat: widget.latitude,
      lng: widget.longitude,
      stdWord: widget.stdWord,
    );

    if (widget.defaultZipCode != null) {
      _controller.setZipCode(widget.defaultZipCode!, stdWord: widget.stdWord);
    } else if (widget.defaultCountyCode != null) {
      _controller.setCountyCode(
        widget.defaultCountyCode!,
        stdWord: widget.stdWord,
      );
    }
  }

  void _onControllerChanged() => setState(() {});

  /// 當使用者選擇縣市時觸發
  /// Triggered when user selects a county
  void _onCountySelected(TaiwanCityModel? county) {
    _controller.selectCounty(
      county,
      whitelistZipCode: widget.whitelistZipCode,
      blacklistZipCode: widget.blacklistZipCode,
      lat: widget.latitude,
      lng: widget.longitude,
      stdWord: widget.stdWord,
    );
    _callOnChange(ChangeType.county);
  }

  /// 當使用者選擇地區時觸發
  /// Triggered when user selects a district
  void _onDistrictSelected(TaiwanCityModel? district) {
    _controller.selectDistrict(district, stdWord: widget.stdWord);
    _callOnChange(ChangeType.district);
  }

  /// 關閉鍵盤、call onChange.
  /// Close keyboard and call onChange
  void _callOnChange(ChangeType changeType) {
    _closeKeyboard();
    if (widget.onChange != null) {
      widget.onChange!(
        changeType,
        _controller.selectedCountyModel,
        _controller.selectedDistrictModel,
      );
    }
  }

  /// 關閉鍵盤
  /// Close keyboard
  void _closeKeyboard() {
    FocusManager.instance.primaryFocus?.unfocus();
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);

    // 如果 Controller 不是外部傳的才 dispose
    // Only dispose if controller is not provided externally
    if (widget.controller == null) {
      _controller.dispose();
    }

    super.dispose();
  }

  /// build 縣市下拉選單
  /// Build county dropdown
  ///
  /// 預設使用 DropdownMenu，有自訂 Builder 就使用自訂 Builder
  /// Uses DropdownMenu by default, uses custom builder if provided
  Widget _buildCountyDropdown() {
    if (widget.countyBuilder != null) {
      return widget.countyBuilder!(
        context,
        _controller.counties,
        _controller.selectedCounty,
        _onCountySelected,
        _countyHint,
      );
    }

    return DropdownMenu<TaiwanCityModel>(
      key: ValueKey(
        'county_${_controller.selectedCounty?.countyId ?? 'CountyDropdown'}',
      ),
      requestFocusOnTap: widget.searchable,
      initialSelection: _controller.selectedCounty,
      hintText: _countyHint,
      inputDecorationTheme: InputDecorationTheme(
        border: widget.border,
        enabledBorder: widget.border,
        focusedBorder: widget.border,
      ),
      dropdownMenuEntries: _controller.counties.map((county) {
        return DropdownMenuEntry<TaiwanCityModel>(
          value: county,
          label: widget.language.isChinese
              ? county.countyName
              : county.countyEng,
        );
      }).toList(),
      onSelected: _onCountySelected,
      expandedInsets: EdgeInsets.zero,
      menuStyle: MenuStyle(
        maximumSize: WidgetStateProperty.all(
          Size.fromHeight(widget.menuHeight),
        ),
      ),
    );
  }

  /// build 地區下拉選單
  /// Build district dropdown
  ///
  /// 預設使用 DropdownMenu，有自訂 Builder 就使用自訂 Builder
  /// Uses DropdownMenu by default, uses custom builder if provided
  Widget _buildDistrictDropdown() {
    if (widget.districtBuilder != null) {
      return widget.districtBuilder!(
        context,
        _controller.districts,
        _controller.selectedDistrict,
        _controller.selectedCounty != null ? _onDistrictSelected : null,
        _districtHint,
        _controller.selectedCounty != null,
      );
    }

    return DropdownMenu<TaiwanCityModel>(
      key: ValueKey(
        'district_${_controller.selectedDistrict?.townId ?? 'DistrictDropdown'}',
      ),
      requestFocusOnTap: widget.searchable,
      initialSelection: _controller.selectedDistrict,
      hintText: _districtHint,
      enabled: _controller.selectedCounty != null,
      inputDecorationTheme: InputDecorationTheme(
        border: widget.border,
        enabledBorder: widget.border,
        focusedBorder: widget.border,
      ),
      dropdownMenuEntries: _controller.districts.map((district) {
        return DropdownMenuEntry<TaiwanCityModel>(
          value: district,
          label:
              (widget.showZipCode ? '(${district.zipCode.toString()}) ' : '') +
              (widget.language.isChinese
                  ? district.townName
                  : district.townEng),
        );
      }).toList(),
      onSelected: _controller.selectedCounty != null
          ? _onDistrictSelected
          : null,
      expandedInsets: EdgeInsets.zero,
      menuStyle: MenuStyle(
        maximumSize: WidgetStateProperty.all(
          Size.fromHeight(widget.menuHeight),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, child) {
        final countyWidget = _buildCountyDropdown();

        if (widget.onlyCounty) {
          if (widget.layoutBuilder != null) {
            return widget.layoutBuilder!(
              context,
              countyWidget,
              SizedBox.shrink(),
            );
          }

          return countyWidget;
        }

        final districtWidget = _buildDistrictDropdown();

        if (widget.layoutBuilder != null) {
          return widget.layoutBuilder!(context, countyWidget, districtWidget);
        }

        if (widget.layoutDirection == LayoutDirection.vertical) {
          return Column(
            mainAxisAlignment: widget.mainAxisAlignment,
            crossAxisAlignment: widget.crossAxisAlignment,
            mainAxisSize: widget.mainAxisSize,
            children: [
              countyWidget,
              SizedBox(height: widget.spacing),
              districtWidget,
            ],
          );
        }

        return Row(
          mainAxisAlignment: widget.mainAxisAlignment,
          crossAxisAlignment: widget.crossAxisAlignment,
          mainAxisSize: widget.mainAxisSize,
          children: [
            Expanded(child: countyWidget),
            SizedBox(width: widget.spacing),
            Expanded(child: districtWidget),
          ],
        );
      },
    );
  }
}
