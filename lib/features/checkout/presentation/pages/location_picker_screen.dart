import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart' as geo;
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

import '../../../../core/app_config/app_bootstrap_service.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_strings.dart';
import '../widgets/location_picker_bottom_panel.dart';
import '../widgets/location_picker_search_bar.dart';

class LocationPickerScreen extends StatefulWidget {
  final double? initialLat;
  final double? initialLng;

  const LocationPickerScreen({
    super.key,
    this.initialLat,
    this.initialLng,
  });

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  final TextEditingController _searchController = TextEditingController();

  MapboxMap? _mapboxMap;
  Point? _currentCenter;
  Timer? _reverseDebounce;
  bool _isMapReady = false;
  bool _isSearching = false;
  bool _isResolvingAddress = false;
  String? _selectedAddress;

  late final bool _isMapboxAvailable;
  late final double _defaultLatitude;
  late final double _defaultLongitude;

  @override
  void initState() {
    super.initState();
    final mapboxSettings = AppBootstrapService.instance.settings.integrations.mapbox;
    _isMapboxAvailable = mapboxSettings.isConfigured;
    _defaultLatitude = mapboxSettings.defaultCenter?.latitude ?? 24.7136;
    _defaultLongitude = mapboxSettings.defaultCenter?.longitude ?? 46.6753;

    if (_isMapboxAvailable) {
      MapboxOptions.setAccessToken(mapboxSettings.publicToken.trim());
    }

    _currentCenter = Point(
      coordinates: Position(
        widget.initialLng ?? _defaultLongitude,
        widget.initialLat ?? _defaultLatitude,
      ),
    );
  }

  @override
  void dispose() {
    _reverseDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  String _formatPlacemark(Placemark? placemark) {
    final parts = <String?>[
      placemark?.subLocality,
      placemark?.street,
      placemark?.locality,
    ].whereType<String>().where((part) => part.trim().isNotEmpty).toList();

    if (parts.isEmpty) {
      return 'تم تحديد الموقع من الخريطة';
    }
    return parts.join('، ');
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _onMapCreated(MapboxMap mapboxMap) {
    _mapboxMap = mapboxMap;
    setState(() {
      _isMapReady = true;
    });
    _refreshAddress();
  }

  Future<void> _onCameraChanged(CameraChangedEventData data) async {
    if (_mapboxMap == null) return;
    final cameraState = await _mapboxMap!.getCameraState();
    _currentCenter = cameraState.center;
    _reverseDebounce?.cancel();
    _reverseDebounce = Timer(const Duration(milliseconds: 450), _refreshAddress);
  }

  Future<void> _refreshAddress() async {
    final center = _currentCenter;
    if (center == null) return;

    setState(() {
      _isResolvingAddress = true;
    });

    try {
      final placemarks = await placemarkFromCoordinates(
        center.coordinates.lat.toDouble(),
        center.coordinates.lng.toDouble(),
      );
      if (!mounted) return;
      setState(() {
        _selectedAddress = _formatPlacemark(placemarks.isNotEmpty ? placemarks.first : null);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _selectedAddress = 'تم تحديد الموقع على الخريطة';
      });
    }

    if (!mounted) return;
    setState(() {
      _isResolvingAddress = false;
    });
  }

  Future<void> _searchLocation() async {
    final query = _searchController.text.trim();
    if (query.isEmpty || _mapboxMap == null) return;

    setState(() {
      _isSearching = true;
    });

    try {
      final results = await locationFromAddress(query);
      if (results.isEmpty) {
        _showMessage('لم يتم العثور على موقع مطابق');
        return;
      }

      final result = results.first;
      _mapboxMap!.setCamera(
        CameraOptions(
          center: Point(coordinates: Position(result.longitude, result.latitude)),
          zoom: 15,
        ),
      );
    } catch (_) {
      _showMessage('تعذر البحث عن هذا العنوان');
    }

    if (!mounted) return;
    setState(() {
      _isSearching = false;
    });
  }

  Future<void> _goToMyLocation() async {
    if (_mapboxMap == null) return;

    try {
      final position = await geo.Geolocator.getCurrentPosition();
      _mapboxMap!.setCamera(
        CameraOptions(
          center: Point(coordinates: Position(position.longitude, position.latitude)),
          zoom: 15,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      _showMessage(AppStrings.failedToGetLocation.tr(context));
    }
  }

  void _confirmLocation() {
    if (!_isMapReady || _currentCenter == null) return;

    Navigator.pop(context, {
      'lat': _currentCenter!.coordinates.lat,
      'lng': _currentCenter!.coordinates.lng,
      'address': _selectedAddress ?? 'تم تحديد الموقع من الخريطة',
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isMapboxAvailable) {
      return Scaffold(
        appBar: AppBar(
          title: Text(AppStrings.selectLocation.tr(context)),
          centerTitle: true,
        ),
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24.r),
            child: Text(
              AppStrings.locationNotAvailable.tr(context),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.selectLocation.tr(context)),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          MapWidget(
            key: const ValueKey('location_picker_map'),
            onMapCreated: _onMapCreated,
            onCameraChangeListener: _onCameraChanged,
            cameraOptions: CameraOptions(
              center: _currentCenter,
              zoom: 12,
            ),
          ),
          Positioned(
            top: 12.h,
            left: 12.w,
            right: 64.w,
            child: LocationPickerSearchBar(
              controller: _searchController,
              isSearching: _isSearching,
              onSearch: _searchLocation,
            ),
          ),
          Positioned(
            top: 12.h,
            right: 12.w,
            child: FloatingActionButton.small(
              heroTag: 'location_picker_my_location',
              onPressed: _goToMyLocation,
              backgroundColor: Theme.of(context).cardColor,
              child: Icon(Icons.my_location, color: AppColors.primary),
            ),
          ),
          IgnorePointer(
            child: Center(
              child: Padding(
                padding: EdgeInsets.only(bottom: 35.h),
                child: Icon(Icons.location_on, color: AppColors.primary, size: 45.r),
              ),
            ),
          ),
          Positioned(
            left: 16.w,
            right: 16.w,
            bottom: 24.h,
            child: LocationPickerBottomPanel(
              isResolvingAddress: _isResolvingAddress,
              selectedAddress: _selectedAddress,
              canConfirm: _isMapReady && _currentCenter != null,
              onConfirm: _confirmLocation,
            ),
          ),
        ],
      ),
    );
  }
}
