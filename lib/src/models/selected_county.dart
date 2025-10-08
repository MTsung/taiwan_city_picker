/// 使用者已選擇的縣市資料 Model
/// User selected county data model
class SelectedCounty {
  /// 縣市名稱（example: 台北市、新北市）
  final String name;

  /// 縣市代碼（example: 63000、65000）
  final String code;

  /// 縣市 ID（example: A、F）
  final String id;

  const SelectedCounty({
    required this.name,
    required this.code,
    required this.id,
  });

  @override
  String toString() => 'SelectedCounty(name: $name, code: $code, id: $id)';
}
