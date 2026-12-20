import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/features/chat/domain/entities/shared_map_link.dart';

void main() {
  test(
    'current fix creates an encoded Maps URL, including zero coordinates',
    () {
      final uri = SharedMapLink.current(0, 31.2345).uri;
      expect(uri.host, 'www.google.com');
      expect(uri.queryParameters, {'api': '1', 'query': '0.0,31.2345'});
      expect(SharedMapLink.parse(uri.toString())?.uri, uri);
    },
  );
  test('invalid GPS cannot turn into a shared point', () {
    for (final lat in [double.nan, double.infinity, 91.0]) {
      expect(() => SharedMapLink.current(lat, 0), throwsArgumentError);
    }
  });
  test(
    'recognizes Maps links embedded in shared text without changing them',
    () {
      for (final value in [
        'https://maps.app.goo.gl/location-token',
        'https://goo.gl/maps/location-token',
        'https://maps.google.com/?q=30,31',
        'https://www.google.com/maps/@?api=1&map_action=map',
      ]) {
        expect(SharedMapLink.parse('My location\n$value')?.message, value);
      }
    },
  );
  test(
    'rejects lookalikes, credentials, unsupported protocols and oversized input',
    () {
      for (final value in [
        'https://maps.app.goo.gl.evil.test/location',
        'https://evil.test/maps',
        'https://google.com/login',
        'http://maps.google.com/?q=1,2',
        'https://user@maps.google.com/?q=1,2',
        'https://maps.google.com:8443/?q=1,2',
        'https://maps.app.goo.gl/',
        '${'x' * 2000}https://maps.app.goo.gl/token',
      ]) {
        expect(SharedMapLink.parse(value), isNull, reason: value);
      }
    },
  );
}
