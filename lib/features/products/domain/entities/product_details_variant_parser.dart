import 'product_details_support.dart';

List<MeatType> parseProductVariants(Map<String, dynamic> json) {
  final variants = (json['variants'] as List<dynamic>? ?? const [])
      .map((item) => Map<String, dynamic>.from(item as Map))
      .toList();

  if (variants.isEmpty) {
    final defaultVariantId = json['default_variant_id'];
    return [
      MeatType(
        id: 0,
        name: '',
        code: '#FFFFFF',
        images: const [],
        cuts: [
          MeatCut(
            cutId: defaultVariantId is int ? defaultVariantId : 0,
            name: '',
            price:
                double.tryParse(
                  json['price']?.toString() ??
                      (json['pricing'] is Map
                          ? json['pricing']['price']?.toString()
                          : '0') ??
                      '0',
                ) ??
                0,
            stock: json['in_stock'] == true ? 1 : 0,
          ),
        ],
      ),
    ];
  }

  final variantPicker = json['variant_picker'];
  if (variantPicker != null &&
      variantPicker['attributes'] != null &&
      (variantPicker['attributes'] as List).isNotEmpty) {
    final attributes = (variantPicker['attributes'] as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    final firstAttr = attributes.first;
    final firstAttrValues = (firstAttr['values'] as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    Map<String, dynamic>? secondAttr;
    if (attributes.length > 1) {
      secondAttr = attributes[1];
    }

    List<MeatType> types = [];
    for (var val in firstAttrValues) {
      final matchingVariants = variants.where((v) {
        final attrs = (v['attributes'] as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        return attrs.any(
          (a) =>
              a['attribute_id'] == firstAttr['id'] &&
              a['value_id'] == val['id'],
        );
      }).toList();

      if (matchingVariants.isNotEmpty) {
        List<MeatCut> cuts = matchingVariants.map((v) {
          String cutName = '';
          if (secondAttr != null) {
            final attrs = (v['attributes'] as List)
                .map((e) => Map<String, dynamic>.from(e as Map))
                .toList();
            final matchingAttr = attrs.firstWhere(
              (a) => a['attribute_id'] == secondAttr!['id'],
              orElse: () => <String, dynamic>{},
            );
            cutName =
                matchingAttr['value']?.toString() ??
                v['name']?.toString() ??
                '';
          } else {
            cutName = val['label']?.toString() ?? '';
          }

          return MeatCut(
            cutId: v['id'] ?? 0,
            name: cutName.isNotEmpty ? cutName : (v['name']?.toString() ?? ''),
            price: double.tryParse(v['price']?.toString() ?? '0') ?? 0,
            stock: v['in_stock'] == true ? 1 : 0,
          );
        }).toList();

        // Try to get images from the first matching variant
        List<MeatTypeImage> typeImages = [];
        if (matchingVariants.first['images'] != null &&
            (matchingVariants.first['images'] as List).isNotEmpty) {
          typeImages = (matchingVariants.first['images'] as List)
              .asMap()
              .entries
              .map(
                (e) => MeatTypeImage(
                  id: e.key,
                  url: e.value.toString(),
                  sortOrder: e.key,
                ),
              )
              .toList();
        }

        types.add(
          MeatType(
            id: val['id'] ?? 0,
            name: val['label']?.toString() ?? '',
            code: val['hex']?.toString() ?? '#FFFFFF',
            images: typeImages,
            cuts: cuts,
          ),
        );
      }
    }
    return types;
  }

  // Fallback if no variant_picker but variants exist
  return [
    MeatType(
      id: 0,
      name: '',
      code: '#FFFFFF',
      images: const [],
      cuts: variants
          .map(
            (variant) => MeatCut(
              cutId: variant['id'] ?? 0,
              name: variant['name']?.toString() ?? '',
              price: double.tryParse(variant['price']?.toString() ?? '0') ?? 0,
              stock: variant['stock'] ?? (variant['in_stock'] == true ? 1 : 0),
            ),
          )
          .toList(),
    ),
  ];
}
