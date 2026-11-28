import 'package:flutter/material.dart';

class MapFilterOptions {
  static const List<String> governorates = [
    'القاهرة',
    'الجيزة',
    'الإسكندرية',
    'القليوبية',
    'الشرقية',
    'الدقهلية',
    'بورسعيد',
    'السويس',
  ];

  static const List<Map<String, dynamic>> popularFilters = [
    {
      'title': 'معرض سيارات',
      'icon': Icons.directions_car_filled_rounded,
      'image': 'assets/images/categories/cat_vehicles.webp',
      'category': 'معرض سيارات',
    },
    {
      'title': 'ورشة ميكانيكا',
      'icon': Icons.build_rounded,
      'image': 'assets/images/categories/cat_maintenance.webp',
      'category': 'ورشة ميكانيكا',
    },
    {
      'title': 'ونش',
      'icon': Icons.local_shipping_rounded,
      'image': 'assets/images/categories/cat_roadside.webp',
      'category': 'ونش',
    },
    {
      'title': 'مركز تلميع وبوليش',
      'icon': Icons.auto_awesome_rounded,
      'image': 'assets/images/categories/cat_detailing.webp',
      'category': 'العناية والتجميل',
    },
  ];

  static const Map<String, String> popularToServiceMap = {
    'معرض سيارات': 'معارض وسيارات',
    'ورشة ميكانيكا': 'الصيانة والإصلاح',
    'ونش': 'المساعدة على الطريق',
    'مركز تلميع وبوليش': 'العناية والتجميل',
  };

  static const Map<String, String> serviceToPopularMap = {
    'معارض وسيارات': 'معرض سيارات',
    'الصيانة والإصلاح': 'ورشة ميكانيكا',
    'المساعدة على الطريق': 'ونش',
    'العناية والتجميل': 'مركز تلميع وبوليش',
  };

  static const List<Map<String, dynamic>> services = [
    {'name': 'الكل', 'image': null, 'icon': Icons.grid_view_rounded},
    {
      'name': 'الصيانة والإصلاح',
      'image': 'assets/images/categories/cat_maintenance.webp',
      'icon': Icons.build_rounded,
    },
    {
      'name': 'معارض وسيارات',
      'image': 'assets/images/categories/cat_vehicles.webp',
      'icon': Icons.directions_car_filled_rounded,
    },
    {
      'name': 'المساعدة على الطريق',
      'image': 'assets/images/categories/cat_roadside.webp',
      'icon': Icons.support_agent_rounded,
    },
    {
      'name': 'العناية والتجميل',
      'image': 'assets/images/categories/cat_detailing.webp',
      'icon': Icons.auto_awesome_rounded,
    },
    {
      'name': 'الإطارات والبطاريات',
      'image': 'assets/images/categories/cat_tires_batteries.webp',
      'icon': Icons.battery_charging_full_rounded,
    },
  ];
}
