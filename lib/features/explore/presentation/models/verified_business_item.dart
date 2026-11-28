import 'package:flutter/material.dart';

class VerifiedBusinessItem {
  final String id;
  final String name;
  final String categoryName;
  final String categoryId;
  final String subCategory;
  final String city;
  final String rating;
  final String reviewsCount;
  final String logoText;
  final Color logoBg;
  final bool isVerified;

  const VerifiedBusinessItem({
    required this.id,
    required this.name,
    required this.categoryName,
    required this.categoryId,
    required this.subCategory,
    required this.city,
    required this.rating,
    required this.reviewsCount,
    required this.logoText,
    required this.logoBg,
    this.isVerified = true,
  });
}
