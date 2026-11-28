class Partner {
  final String name;
  final String nameEn;
  final String category;
  final String categoryEn;
  final String asset;

  const Partner({
    required this.name,
    required this.nameEn,
    required this.category,
    required this.categoryEn,
    required this.asset,
  });

  String localizedName(String languageCode) =>
      languageCode == 'en' ? nameEn : name;

  String localizedCategory(String languageCode) =>
      languageCode == 'en' ? categoryEn : category;
}
