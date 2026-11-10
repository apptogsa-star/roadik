class AppLanguage {
  final int id;
  final String code;
  final String name;
  final bool isDefault;
  final bool isRtl;

  const AppLanguage({
    required this.id,
    required this.code,
    required this.name,
    required this.isDefault,
    this.isRtl = true,
  });

  factory AppLanguage.fromJson(Map<String, dynamic> json) {
    return AppLanguage(
      id: json['id'] ?? 0,
      code: json['code']?.toString() ?? 'ar',
      name: json['name']?.toString() ?? '',
      isDefault: json['is_default'] == true || json['is_default'] == 1,
      isRtl: json['is_rtl'] == true || json['is_rtl'] == 1 || (json['code']?.toString() == 'ar'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'is_default': isDefault,
      'is_rtl': isRtl,
    };
  }
}
