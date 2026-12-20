class SharedMapLink {
  const SharedMapLink(this.uri);

  final Uri uri;

  static SharedMapLink current(double latitude, double longitude) {
    if (!latitude.isFinite ||
        !longitude.isFinite ||
        latitude.abs() > 90 ||
        longitude.abs() > 180) {
      throw ArgumentError('Invalid location coordinates');
    }
    return SharedMapLink(
      Uri.https('www.google.com', '/maps/search/', {
        'api': '1',
        'query': '$latitude,$longitude',
      }),
    );
  }

  static SharedMapLink? parse(String text) {
    if (text.length > 2000) return null;
    for (final match in RegExp(r'https://[^\s<>]+').allMatches(text)) {
      final value = match.group(0)!.replaceFirst(RegExp(r'[.,،؛!?)\]}]+$'), '');
      final uri = Uri.tryParse(value);
      if (uri == null ||
          uri.userInfo.isNotEmpty ||
          (uri.hasPort && uri.port != 443)) {
        continue;
      }
      final host = uri.host.toLowerCase();
      final valid = switch (host) {
        'www.google.com' ||
        'google.com' => uri.path == '/maps' || uri.path.startsWith('/maps/'),
        'maps.google.com' => true,
        'maps.app.goo.gl' => uri.path.length > 1,
        'goo.gl' => uri.path.startsWith('/maps/'),
        _ => false,
      };
      if (valid) return SharedMapLink(uri);
    }
    return null;
  }

  String get message => uri.toString();
}
