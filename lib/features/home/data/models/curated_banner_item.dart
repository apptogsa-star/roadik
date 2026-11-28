import 'package:flutter/material.dart';

class CuratedBannerItem {
  final String titleKey;
  final String subtitleKey;
  final String badgeTextKey;
  final Color badgeColor;
  final String assetPath;
  final String categoryId;
  final String categoryName;

  const CuratedBannerItem({
    required this.titleKey,
    required this.subtitleKey,
    required this.badgeTextKey,
    required this.badgeColor,
    required this.assetPath,
    required this.categoryId,
    required this.categoryName,
  });
}
