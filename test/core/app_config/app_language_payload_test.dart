import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';

void main() {
  test('documented languages data list is parsed', () {
    final languages = AppBootstrapService.parseLanguages({
      'status': true,
      'data': [
        {'code': 'ar', 'name': 'العربية', 'is_default': true, 'is_rtl': true},
        {'code': 'en', 'name': 'English', 'is_default': false, 'is_rtl': false},
      ],
    });

    expect(languages?.map((language) => language.code), ['ar', 'en']);
    expect(languages?.first.isDefault, isTrue);
  });

  test('existing nested languages payload remains supported', () {
    final languages = AppBootstrapService.parseLanguages({
      'data': {
        'languages': [
          {
            'code': 'en',
            'name': 'English',
            'is_default': true,
            'is_rtl': false,
          },
        ],
      },
    });

    expect(languages?.single.code, 'en');
  });
}
