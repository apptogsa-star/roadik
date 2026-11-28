import 'package:roadik/core/utils/app_strings.dart';

enum DemoBusinessRequestKind { service, roadside, product, vehicle }

class DemoBusinessService {
  const DemoBusinessService({
    required this.id,
    required this.titleKey,
    required this.descriptionKey,
    required this.requestKind,
    this.requiresAppointment = false,
  });

  final String id;
  final String titleKey;
  final String descriptionKey;
  final DemoBusinessRequestKind requestKind;
  final bool requiresAppointment;
}

class DemoBusinessWork {
  const DemoBusinessWork({required this.titleKey, required this.thumbnailPath});

  final String titleKey;
  final String thumbnailPath;
}

class DemoPublicBusinessContent {
  const DemoPublicBusinessContent({
    required this.descriptionKey,
    required this.services,
    required this.recentWorks,
  });

  final String descriptionKey;
  final List<DemoBusinessService> services;
  final List<DemoBusinessWork> recentWorks;

  factory DemoPublicBusinessContent.forCategory({
    String? categoryId,
    String? categoryName,
  }) {
    final category = '${categoryId ?? ''} ${categoryName ?? ''}'.toLowerCase();
    if (category.contains('vehicle') ||
        category.contains('showroom') ||
        category.contains('معرض') ||
        category.contains('سيارات')) {
      return const DemoPublicBusinessContent(
        descriptionKey: AppStringsCatalog03.demoShowroomDescription,
        recentWorks: [
          DemoBusinessWork(
            titleKey: AppStringsCatalog03.demoShowroomWorkOne,
            thumbnailPath: 'assets/images/reels/reel_new_cars.webp',
          ),
          DemoBusinessWork(
            titleKey: AppStringsCatalog03.demoShowroomWorkTwo,
            thumbnailPath: 'assets/images/reels/reel_used_cars.webp',
          ),
        ],
        services: [
          DemoBusinessService(
            id: 'vehicle-availability',
            titleKey: AppStringsCatalog03.carAvailabilityInquiry,
            descriptionKey: AppStringsCatalog03.vehicleAvailabilityDescription,
            requestKind: DemoBusinessRequestKind.vehicle,
          ),
          DemoBusinessService(
            id: 'vehicle-viewing',
            titleKey: AppStringsCatalog03.inspectionAppointment,
            descriptionKey: AppStringsCatalog03.vehicleViewingDescription,
            requestKind: DemoBusinessRequestKind.vehicle,
            requiresAppointment: true,
          ),
          DemoBusinessService(
            id: 'vehicle-pricing',
            titleKey: AppStringsCatalog03.pricingInquiry,
            descriptionKey: AppStringsCatalog03.vehiclePricingDescription,
            requestKind: DemoBusinessRequestKind.vehicle,
          ),
        ],
      );
    }

    if (category.contains('roadside') ||
        category.contains('towing') ||
        category.contains('ونش') ||
        category.contains('إنقاذ')) {
      return const DemoPublicBusinessContent(
        descriptionKey: AppStringsCatalog03.demoRoadsideDescription,
        recentWorks: [
          DemoBusinessWork(
            titleKey: AppStringsCatalog03.demoRoadsideWorkOne,
            thumbnailPath: 'assets/images/reels/reel_roadside.webp',
          ),
          DemoBusinessWork(
            titleKey: AppStringsCatalog03.demoRoadsideWorkTwo,
            thumbnailPath: 'assets/images/reels/reel_batteries.webp',
          ),
        ],
        services: [
          DemoBusinessService(
            id: 'roadside-towing',
            titleKey: AppStringsCatalog03.towingService,
            descriptionKey: AppStringsCatalog03.towingServiceDescription,
            requestKind: DemoBusinessRequestKind.roadside,
          ),
          DemoBusinessService(
            id: 'roadside-battery',
            titleKey: AppStringsCatalog03.batteryAssistance,
            descriptionKey: AppStringsCatalog03.batteryAssistanceDescription,
            requestKind: DemoBusinessRequestKind.roadside,
          ),
        ],
      );
    }

    if (category.contains('products') ||
        category.contains('زيوت') ||
        category.contains('بطاريات')) {
      return const DemoPublicBusinessContent(
        descriptionKey: AppStringsCatalog03.demoProductBusinessDescription,
        recentWorks: [
          DemoBusinessWork(
            titleKey: AppStringsCatalog03.demoProductWorkOne,
            thumbnailPath: 'assets/images/reels/reel_batteries.webp',
          ),
          DemoBusinessWork(
            titleKey: AppStringsCatalog03.demoProductWorkTwo,
            thumbnailPath: 'assets/images/reels/reel_maintenance.webp',
          ),
        ],
        services: [
          DemoBusinessService(
            id: 'product-battery',
            titleKey: AppStringsCatalog03.carBatteryService,
            descriptionKey: AppStringsCatalog03.carBatteryServiceDescription,
            requestKind: DemoBusinessRequestKind.product,
          ),
          DemoBusinessService(
            id: 'product-oils',
            titleKey: AppStringsCatalog03.oilsAndFiltersService,
            descriptionKey: AppStringsCatalog03.oilsAndFiltersDescription,
            requestKind: DemoBusinessRequestKind.product,
          ),
        ],
      );
    }

    return const DemoPublicBusinessContent(
      descriptionKey: AppStringsCatalog03.demoWorkshopDescription,
      recentWorks: [
        DemoBusinessWork(
          titleKey: AppStringsCatalog03.demoWorkshopWorkOne,
          thumbnailPath: 'assets/images/reels/reel_electrical.webp',
        ),
        DemoBusinessWork(
          titleKey: AppStringsCatalog03.demoWorkshopWorkTwo,
          thumbnailPath: 'assets/images/reels/reel_maintenance.webp',
        ),
      ],
      services: [
        DemoBusinessService(
          id: 'service-diagnostics',
          titleKey: AppStringsCatalog03.carDiagnosticsService,
          descriptionKey: AppStringsCatalog03.carDiagnosticsDescription,
          requestKind: DemoBusinessRequestKind.service,
        ),
        DemoBusinessService(
          id: 'service-appointment',
          titleKey: AppStringsCatalog03.bookAppointment,
          descriptionKey: AppStringsCatalog03.workshopAppointmentDescription,
          requestKind: DemoBusinessRequestKind.service,
          requiresAppointment: true,
        ),
      ],
    );
  }
}
