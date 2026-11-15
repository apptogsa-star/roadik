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
        descriptionKey: AppStrings.demoShowroomDescription,
        recentWorks: [
          DemoBusinessWork(
            titleKey: AppStrings.demoShowroomWorkOne,
            thumbnailPath: 'assets/images/reels/reel_new_cars.webp',
          ),
          DemoBusinessWork(
            titleKey: AppStrings.demoShowroomWorkTwo,
            thumbnailPath: 'assets/images/reels/reel_used_cars.webp',
          ),
        ],
        services: [
          DemoBusinessService(
            id: 'vehicle-availability',
            titleKey: AppStrings.carAvailabilityInquiry,
            descriptionKey: AppStrings.vehicleAvailabilityDescription,
            requestKind: DemoBusinessRequestKind.vehicle,
          ),
          DemoBusinessService(
            id: 'vehicle-viewing',
            titleKey: AppStrings.inspectionAppointment,
            descriptionKey: AppStrings.vehicleViewingDescription,
            requestKind: DemoBusinessRequestKind.vehicle,
            requiresAppointment: true,
          ),
          DemoBusinessService(
            id: 'vehicle-pricing',
            titleKey: AppStrings.pricingInquiry,
            descriptionKey: AppStrings.vehiclePricingDescription,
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
        descriptionKey: AppStrings.demoRoadsideDescription,
        recentWorks: [
          DemoBusinessWork(
            titleKey: AppStrings.demoRoadsideWorkOne,
            thumbnailPath: 'assets/images/reels/reel_roadside.webp',
          ),
          DemoBusinessWork(
            titleKey: AppStrings.demoRoadsideWorkTwo,
            thumbnailPath: 'assets/images/reels/reel_batteries.webp',
          ),
        ],
        services: [
          DemoBusinessService(
            id: 'roadside-towing',
            titleKey: AppStrings.towingService,
            descriptionKey: AppStrings.towingServiceDescription,
            requestKind: DemoBusinessRequestKind.roadside,
          ),
          DemoBusinessService(
            id: 'roadside-battery',
            titleKey: AppStrings.batteryAssistance,
            descriptionKey: AppStrings.batteryAssistanceDescription,
            requestKind: DemoBusinessRequestKind.roadside,
          ),
        ],
      );
    }

    if (category.contains('products') ||
        category.contains('زيوت') ||
        category.contains('بطاريات')) {
      return const DemoPublicBusinessContent(
        descriptionKey: AppStrings.demoProductBusinessDescription,
        recentWorks: [
          DemoBusinessWork(
            titleKey: AppStrings.demoProductWorkOne,
            thumbnailPath: 'assets/images/reels/reel_batteries.webp',
          ),
          DemoBusinessWork(
            titleKey: AppStrings.demoProductWorkTwo,
            thumbnailPath: 'assets/images/reels/reel_maintenance.webp',
          ),
        ],
        services: [
          DemoBusinessService(
            id: 'product-battery',
            titleKey: AppStrings.carBatteryService,
            descriptionKey: AppStrings.carBatteryServiceDescription,
            requestKind: DemoBusinessRequestKind.product,
          ),
          DemoBusinessService(
            id: 'product-oils',
            titleKey: AppStrings.oilsAndFiltersService,
            descriptionKey: AppStrings.oilsAndFiltersDescription,
            requestKind: DemoBusinessRequestKind.product,
          ),
        ],
      );
    }

    return const DemoPublicBusinessContent(
      descriptionKey: AppStrings.demoWorkshopDescription,
      recentWorks: [
        DemoBusinessWork(
          titleKey: AppStrings.demoWorkshopWorkOne,
          thumbnailPath: 'assets/images/reels/reel_electrical.webp',
        ),
        DemoBusinessWork(
          titleKey: AppStrings.demoWorkshopWorkTwo,
          thumbnailPath: 'assets/images/reels/reel_maintenance.webp',
        ),
      ],
      services: [
        DemoBusinessService(
          id: 'service-diagnostics',
          titleKey: AppStrings.carDiagnosticsService,
          descriptionKey: AppStrings.carDiagnosticsDescription,
          requestKind: DemoBusinessRequestKind.service,
        ),
        DemoBusinessService(
          id: 'service-appointment',
          titleKey: AppStrings.bookAppointment,
          descriptionKey: AppStrings.workshopAppointmentDescription,
          requestKind: DemoBusinessRequestKind.service,
          requiresAppointment: true,
        ),
      ],
    );
  }
}
