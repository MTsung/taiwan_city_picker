/// 使用者已選擇的地區資料 Model
/// User selected district data model
class SelectedDistrict {
  /// 地區名稱（example: 中正區、板橋區）
  final String name;

  /// 地區代碼（example: 63000010、65000010）
  final String code;

  /// 地區 ID（example: A01、F01）
  final String id;

  /// 郵遞區號（example: 100、220）
  final int zipCode;

  const SelectedDistrict({
    required this.name,
    required this.code,
    required this.id,
    required this.zipCode,
  });

  @override
  String toString() =>
      'SelectedDistrict(name: $name, code: $code, id: $id, zipCode: $zipCode)';
}
