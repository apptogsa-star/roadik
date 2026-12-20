import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/features/home/data/models/banners_model.dart';

void main() {
  test('keeps server section order and caps sections to the live contract', () {
    final payload = HomePayload.fromJson({
      'status': true,
      'data': {
        'schema_version': 2,
        'sections': [
          {
            'id': 'first',
            'type': 'category_chips',
            'order': 20,
            'display_mode': 'invalid',
            'data': {'items': []},
          },
          {
            'id': 'second',
            'type': 'quick_actions',
            'order': 1,
            'display_mode': 'grid',
            'data': {'actions': []},
          },
          {'id': 'ignored', 'type': 'unknown', 'data': {}},
        ],
        'mobile_layout_contract': {
          'schema_version': 2,
          'max_sections': 2,
          'section_types': ['category_chips', 'quick_actions'],
          'display_modes': {
            'category_chips': ['chips', 'grid', 'carousel'],
            'quick_actions': ['row', 'grid'],
          },
        },
      },
    });

    expect(payload.schemaVersion, 2);
    expect(payload.sections.map((section) => section.id), ['first', 'second']);
    expect(
      payload.sections.first.effectiveDisplayMode(payload.contract),
      'chips',
    );
    expect(
      payload.sections.last.effectiveDisplayMode(payload.contract),
      'grid',
    );
  });

  test(
    'falls back to mobile_layout.sections when the short list is absent',
    () {
      final payload = HomePayload.fromJson({
        'data': {
          'mobile_layout': {
            'schema_version': 2,
            'sections': [
              {
                'id': 'cached',
                'type': 'reels_rail',
                'data': {'items': []},
              },
            ],
          },
        },
      });

      expect(payload.schemaVersion, 2);
      expect(payload.sections.single.id, 'cached');
    },
  );

  test('supports minimal top-level section items and view_all per §4b', () {
    final section = HomeSection.fromJson({
      'id': 'featured_businesses_1',
      'type': 'featured_businesses',
      'display_mode': 'carousel',
      'title': 'Featured',
      'subtitle': null,
      'view_all': {
        'type': 'screen',
        'screen': 'explore',
        'params': {'tab': 'businesses'},
      },
      'view_all_label': 'View all',
      'items': [
        {'id': 12, 'slug': 'city-cars', 'title': 'City Cars'},
      ],
    });

    expect(section.subtitle, '');
    expect(section.items.length, 1);
    expect(section.items.first.raw['slug'], 'city-cars');
    expect(section.viewAll?['screen'], 'explore');
  });

  test('BannerModel prefers mobile_image and preserves image as fallback', () {
    final withBoth = BannerModel.fromJson({
      'id': 1,
      'title': 'Promo',
      'subtitle': 'Details',
      'button_text': 'Open',
      'image': 'https://cdn.example/desktop.webp',
      'mobile_image': 'https://cdn.example/mobile.webp',
    });
    expect(withBoth.image, 'https://cdn.example/mobile.webp');
    expect(withBoth.fallbackImage, 'https://cdn.example/desktop.webp');
    expect(withBoth.buttonText, 'Open');

    final emptyMobile = BannerModel.fromJson({
      'id': 2,
      'image': 'https://cdn.example/desktop.webp',
      'mobile_image': '   ',
    });
    expect(emptyMobile.image, 'https://cdn.example/desktop.webp');
    expect(emptyMobile.fallbackImage, isNull);
  });
}
