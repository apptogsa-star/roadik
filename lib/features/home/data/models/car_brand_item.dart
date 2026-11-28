import 'package:flutter/widgets.dart';

class CarBrandItem {
  final String id;
  final String nameAr;
  final String nameEn;
  final String logoPath;
  final Widget? customEmblem;

  const CarBrandItem({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.logoPath,
    this.customEmblem,
  });
}
