/// 顯示語言
/// Display language
enum Language {
  /// 繁體中文
  zhTW('zh_TW'),

  /// 英文
  enUS('en_US');

  const Language(this.code);

  /// 語言代碼
  final String code;

  /// 是否為英文
  bool get isEnglish => this == Language.enUS;

  /// 是否為繁體中文
  bool get isChinese => this == Language.zhTW;
}
