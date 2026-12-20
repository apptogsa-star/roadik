bool matchesVehicleFilters(
  Map<String, dynamic> item, {
  String? make,
  String? model,
  String? year,
  String? generation,
  String? trim,
}) {
  final filters = <String, String?>{
    'make': make,
    'model': model,
    'year': year,
    'generation': generation,
    'trim': trim,
  };

  return filters.entries.every((filter) {
    final selected = filter.value;
    return selected == null || item[filter.key]?.toString() == selected;
  });
}

bool matchesMapPlaceFilters(
  Map<String, dynamic> place, {
  String? governorate,
  String? area,
  String? category,
  String? popularType,
  String? searchQuery,
}) {
  final name = (place['name'] ?? '').toString();
  final placeCategory = (place['category'] ?? '').toString();
  final city = (place['city'] ?? '').toString();
  final address = (place['address'] ?? '').toString();
  final haystack = '$name $placeCategory $city $address'.toLowerCase();

  if (governorate != null &&
      governorate.isNotEmpty &&
      !_matchesGovernorate(governorate, city, address)) {
    return false;
  }
  if (area != null &&
      area.isNotEmpty &&
      area != 'كل المناطق' &&
      !haystack.contains(area.toLowerCase())) {
    return false;
  }
  if (category != null &&
      category.isNotEmpty &&
      category != 'الكل' &&
      category != 'all' &&
      !_matchesServiceCategory(category, placeCategory)) {
    return false;
  }
  if (popularType != null &&
      popularType.isNotEmpty &&
      !_matchesPopularType(popularType, placeCategory)) {
    return false;
  }
  if (searchQuery != null &&
      searchQuery.trim().isNotEmpty &&
      !haystack.contains(searchQuery.trim().toLowerCase())) {
    return false;
  }
  return true;
}

bool _matchesGovernorate(String governorate, String city, String address) {
  final location = '$city $address';
  switch (governorate) {
    case 'القاهرة':
      return location.contains('القاهرة') ||
          location.contains('مدينة نصر') ||
          location.contains('المعادي') ||
          location.contains('مصر الجديدة') ||
          location.contains('التجمع') ||
          location.contains('شبرا');
    case 'الجيزة':
      return location.contains('الجيزة') ||
          location.contains('أكتوبر') ||
          location.contains('زايد') ||
          location.contains('الدقي') ||
          location.contains('المهندسين') ||
          location.contains('الهرم') ||
          location.contains('فيصل');
    case 'الإسكندرية':
      return location.contains('الإسكندرية') ||
          location.contains('ستانلي') ||
          location.contains('العجمي') ||
          location.contains('سموحة') ||
          location.contains('ميامي');
    default:
      return location.contains(governorate);
  }
}

bool _matchesServiceCategory(String category, String placeCategory) {
  switch (category) {
    case 'الصيانة والإصلاح':
    case 'maintenance-repair':
      return {
        'ورشة ميكانيكا',
        'كهرباء سيارات',
        'ورشة عفشة',
      }.contains(placeCategory);
    case 'معارض وسيارات':
    case 'vehicles':
      return {'معرض سيارات', 'مكتب تأجير سيارات'}.contains(placeCategory);
    case 'المساعدة على الطريق':
    case 'roadside-assistance':
      return {'ونش', 'توصيل وقود'}.contains(placeCategory);
    case 'العناية والتجميل':
    case 'detailing-protection':
      return placeCategory == 'العناية والتجميل';
    case 'الإطارات والبطاريات':
    case 'tires-batteries':
      return placeCategory == 'ورشة عفشة';
    case 'mechanics':
    case 'ميكانيكا':
      return placeCategory == 'ورشة ميكانيكا';
    case 'electrical':
    case 'كهرباء':
      return placeCategory == 'كهرباء سيارات';
    case 'suspension':
    case 'عفشة':
      return placeCategory == 'ورشة عفشة';
    case 'towing':
    case 'ونش':
    case 'ونش وإنقاذ':
      return placeCategory == 'ونش';
    case 'fuel-delivery':
    case 'توصيل وقود':
      return placeCategory == 'توصيل وقود';
    case 'car-wash':
    case 'polish-cleaning':
    case 'غسيل وتلميع':
      return placeCategory == 'العناية والتجميل';
    case 'rental':
    case 'car-rental':
    case 'تأجير سيارات':
      return placeCategory == 'مكتب تأجير سيارات';
    case 'showrooms':
    case 'car-dealership':
    case 'buy-new-vehicle':
      return placeCategory == 'معرض سيارات';
    default:
      return placeCategory == category;
  }
}

bool _matchesPopularType(String popularType, String placeCategory) {
  final normalized = popularType == 'مركز تلميع وبوليش'
      ? 'العناية والتجميل'
      : popularType;
  return _matchesServiceCategory(normalized, placeCategory);
}
