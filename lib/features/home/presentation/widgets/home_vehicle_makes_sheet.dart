import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/home_vehicle_make_strings.dart';
import 'package:roadik/core/localization/vehicle_filter_strings.dart';
import 'package:roadik/core/widgets/custom_dropdown.dart';
import 'package:roadik/core/widgets/custom_dropdown_sheet.dart';
import 'package:roadik/features/explore/data/discovery_api.dart';
import 'package:roadik/injection_container.dart';
import '../../data/repositories/home_vehicle_makes_repository_impl.dart';
import '../../domain/entities/home_vehicle_make.dart';
import '../../domain/repositories/home_vehicle_makes_repository.dart';
import '../controllers/home_vehicle_makes_controller.dart';
import 'home_vehicle_makes_grid.dart';

class HomeVehicleMakesSheet extends StatefulWidget {
  const HomeVehicleMakesSheet({
    super.key,
    this.featured = const [],
    this.repository,
  });
  final List<HomeVehicleMake> featured;
  final HomeVehicleMakesRepository? repository;

  static Future<HomeVehicleMake?> show(
    BuildContext context, {
    List<HomeVehicleMake> featured = const [],
    HomeVehicleMakesRepository? repository,
  }) {
    FocusScope.of(context).unfocus();
    return showModalBottomSheet<HomeVehicleMake>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: HomeVehicleMakesSheet(
          featured: featured,
          repository: repository,
        ),
      ),
    );
  }

  @override
  State<HomeVehicleMakesSheet> createState() => _HomeVehicleMakesSheetState();
}

class _HomeVehicleMakesSheetState extends State<HomeVehicleMakesSheet> {
  late final _controller = HomeVehicleMakesController(
    repository:
        widget.repository ??
        HomeVehicleMakesRepositoryImpl(() => sl<DiscoveryApi>()),
    featured: widget.featured,
  );
  String? _locale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context).languageCode;
    if (_locale == locale) return;
    _locale = locale;
    _controller.load(locale);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) => RoadikDropdownSheet<HomeVehicleMake>(
      key: const Key('home-all-makes-sheet'),
      title: HomeVehicleMakeStrings.title.tr(context),
      isSearchable: true,
      searchHint: HomeVehicleMakeStrings.search.tr(context),
      maxHeightRatio: 0.85,
      items: [
        for (final make in _controller.makes)
          RoadikDropdownItem(
            value: make,
            label: make.name,
            subtitle: make.slug,
          ),
      ],
      contentBuilder: (context, items) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_controller.loading) ...[
            const LinearProgressIndicator(),
            Padding(
              padding: EdgeInsets.all(8.r),
              child: Text(VehicleFilterStrings.loading.tr(context)),
            ),
          ],
          if (_controller.failed)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    HomeVehicleMakeStrings.failed.tr(context),
                    textAlign: TextAlign.center,
                  ),
                  TextButton(
                    key: const Key('home-makes-retry'),
                    onPressed: () => _controller.load(_locale!),
                    child: Text(VehicleFilterStrings.retry.tr(context)),
                  ),
                ],
              ),
            ),
          if (items.isNotEmpty || (!_controller.loading && !_controller.failed))
            Flexible(child: HomeVehicleMakesGrid(items: items)),
        ],
      ),
    ),
  );
}
