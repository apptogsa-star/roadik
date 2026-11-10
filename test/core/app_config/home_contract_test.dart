import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';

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
}
