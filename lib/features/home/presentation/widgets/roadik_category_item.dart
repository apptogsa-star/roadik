import 'package:flutter/material.dart';

class RoadikCategoryItem {
  final String id;
  final String titleKey;
  final String descriptionKey;
  final String imagePath;
  final Color accentColor;

  const RoadikCategoryItem({
    required this.id,
    required this.titleKey,
    required this.descriptionKey,
    required this.imagePath,
    required this.accentColor,
  });
}
