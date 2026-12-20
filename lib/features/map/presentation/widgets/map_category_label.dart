import 'package:flutter/material.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/map_filter_strings.dart';
import '../../../categories/domain/entities/category.dart';
import '../../domain/map_category_filter.dart';

String mapCategoryLabel(
  BuildContext context,
  String value, {
  List<Category> categories = const [],
}) {
  final slug = MapCategoryFilter.slug(value) ?? '';
  for (final category in categories) {
    if (category.slug == slug) return category.name;
    for (final child in category.subCategories) {
      if (child.slug == slug) return child.name;
    }
  }
  if (Localizations.localeOf(context).languageCode == 'en') {
    final label = MapFilterStrings.categoryLabelsEn[slug];
    if (label != null) return label;
  }
  for (final entry in MapCategoryFilter.aliases.entries) {
    if (entry.value == slug && RegExp(r'[\u0600-\u06ff]').hasMatch(entry.key)) {
      return entry.key.tr(context);
    }
  }
  return value.replaceAll('-', ' ');
}
