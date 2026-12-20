class HomeVehicleMakeAssets {
  static const _names = {
    'audi': 'audi',
    'bmw': 'bmw',
    'byd': 'byd',
    'changan': 'changan',
    'chery': 'chery',
    'chevrolet': 'chevrolet',
    'ford': 'ford',
    'geely': 'geely',
    'hyundai': 'hyundai',
    'jeep': 'jeep',
    'kia': 'kia',
    'land-rover': 'landrover',
    'mazda': 'mazda',
    'mercedes-benz': 'mercedes',
    'mitsubishi': 'mitsubishi',
    'nissan': 'nissan',
    'opel': 'opel',
    'porsche': 'porsche',
    'toyota': 'toyota',
  };

  static String? forSlug(String slug) {
    final name = _names[slug.toLowerCase()];
    return name == null ? null : 'assets/images/brands/$name.webp';
  }
}
