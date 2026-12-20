import 'package:geolocator/geolocator.dart';
import 'package:flutter/widgets.dart';
import 'package:roadik/core/location/data/geolocator_location_repository.dart';
import 'package:roadik/core/location/data/location_position_adapter.dart';
import 'package:roadik/core/location/domain/device_location.dart';
import 'package:roadik/core/location/domain/device_location_repository.dart';
import 'package:roadik/core/location/presentation/location_permission_prompt.dart';

class HomeLocationService {
  const HomeLocationService({DeviceLocationRepository? repository})
    : _repository = repository;

  final DeviceLocationRepository? _repository;
  DeviceLocationRepository get repository =>
      _repository ?? GeolocatorLocationRepository.shared;

  Future<Position?> getHomeLocation({bool requestPermission = false}) async {
    final result = await repository.locate(
      request: requestPermission
          ? LocationRequest.firstHomeVisit
          : LocationRequest.passive,
    );
    return result.location?.toPosition();
  }

  Future<Position?> getLastKnownLocationIfAllowed() => getHomeLocation();

  Future<Position?> getCurrentLocation() async {
    final result = await repository.locate(request: LocationRequest.userAction);
    return result.location?.toPosition();
  }

  Future<Position?> getCurrentLocationWithRecovery(BuildContext context) async {
    final position = await getCurrentLocation();
    if (position != null || !context.mounted) return position;
    final result = await repository.locate();
    if (!context.mounted) return null;
    final recovered = await LocationPermissionPrompt.recover(
      context,
      repository: repository,
      result: result,
    );
    return recovered.location?.toPosition();
  }
}
