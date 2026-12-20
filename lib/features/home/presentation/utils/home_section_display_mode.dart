class HomeSectionDisplayMode {
  const HomeSectionDisplayMode._();

  static String forSection(String type, String mode) {
    final supported = switch (type) {
      'slider' => const {'carousel', 'grid'},
      'category_chips' => const {'chips', 'grid', 'carousel'},
      'vehicle_makes' => const {'carousel', 'chips', 'grid', 'list'},
      'reels_rail' || 'sale_reels' => const {'carousel', 'grid'},
      'featured_businesses' => const {'carousel', 'grid', 'list'},
      'nearby_businesses' => const {'list', 'carousel'},
      'quick_actions' => const {'row', 'grid'},
      _ => const {'carousel', 'grid', 'list'},
    };
    if (supported.contains(mode)) return mode;
    return switch (type) {
      'category_chips' => 'chips',
      'nearby_businesses' => 'list',
      'quick_actions' => 'row',
      'vehicle_makes' => 'carousel',
      _ => 'carousel',
    };
  }
}
