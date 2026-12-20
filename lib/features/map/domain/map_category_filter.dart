/// Maps existing mobile shortcuts to the slugs accepted by /map/branches.
class MapCategoryFilter {
  const MapCategoryFilter._();

  static const aliases = {
    'الكل': '',
    'all': '',
    'user': '',
    'معارض وسيارات': 'vehicles',
    'الصيانة والإصلاح': 'maintenance-repair',
    'المساعدة على الطريق': 'roadside-assistance',
    'العناية والتجميل': 'detailing-protection',
    'الحماية والعناية': 'detailing-protection',
    'الإطارات والبطاريات': 'tires-batteries',
    'معرض سيارات': 'car-dealership',
    'مكتب تأجير سيارات': 'car-rental',
    'ورشة ميكانيكا': 'mechanics',
    'كهرباء سيارات': 'electrical',
    'ورشة عفشة': 'suspension',
    'ونش': 'towing',
    'توصيل وقود': 'fuel-delivery',
    'مركز تلميع وبوليش': 'polish-cleaning',
    'showrooms': 'car-dealership',
    'rental': 'car-rental',
    'car-wash': 'car-wash',
  };

  static String? slug(String? category, {String? popularType}) {
    final value = popularType?.trim().isNotEmpty == true
        ? popularType!
        : category;
    if (value == null || value.isEmpty) return null;
    final mapped = aliases[value] ?? value;
    return mapped.isEmpty ? null : mapped;
  }
}
