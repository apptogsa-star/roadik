import 'package:roadik/core/utils/app_strings.dart';

class RoadikReelItem {
  final String id;
  final String title;
  final String authorName;
  final String authorCategory;
  final String thumbnailPath;
  final String views;
  final String duration;
  final String price;
  final String tag;
  final int likes;

  const RoadikReelItem({
    required this.id,
    required this.title,
    required this.authorName,
    required this.authorCategory,
    required this.thumbnailPath,
    required this.views,
    required this.duration,
    required this.price,
    this.tag = AppStringsCatalog07.forSale,
    this.likes = 22,
  });
}
