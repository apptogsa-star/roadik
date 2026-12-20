import 'package:flutter/material.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/location_strings.dart';
import '../data/geolocator_location_repository.dart';
import '../domain/device_location.dart';
import '../domain/device_location_repository.dart';

class LocationPermissionPrompt {
  static Future<LocationAccess> request(
    BuildContext context, {
    DeviceLocationRepository? repository,
    LocationRequest request = LocationRequest.userAction,
  }) async {
    final source = repository ?? GeolocatorLocationRepository.shared;
    final result = await source.locate(request: request);
    if (!context.mounted) return result;
    return recover(context, repository: source, result: result);
  }

  static Future<LocationAccess> recover(
    BuildContext context, {
    required DeviceLocationRepository repository,
    required LocationAccess result,
  }) async {
    if (!context.mounted || !result.offersSettings) return result;
    return await showDialog<LocationAccess>(
          context: context,
          builder: (_) =>
              LocationPermissionDialog(repository: repository, initial: result),
        ) ??
        result;
  }
}

/// Only explicit nearby/location actions can show this recovery. Home never
/// opens it automatically. Returning from settings retries once without a prompt.
class LocationPermissionDialog extends StatefulWidget {
  const LocationPermissionDialog({
    super.key,
    required this.repository,
    required this.initial,
  });

  final DeviceLocationRepository repository;
  final LocationAccess initial;

  @override
  State<LocationPermissionDialog> createState() =>
      _LocationPermissionDialogState();
}

class _LocationPermissionDialogState extends State<LocationPermissionDialog>
    with WidgetsBindingObserver {
  bool _opening = false;
  bool _leftApp = false;
  bool _retrying = false;
  bool _failed = false;

  bool get _serviceOff =>
      widget.initial.status == LocationAccessStatus.serviceDisabled;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _openSettings() async {
    setState(() {
      _opening = true;
      _failed = false;
      _leftApp = false;
    });
    var opened = false;
    try {
      opened = _serviceOff
          ? await widget.repository.openLocationSettings()
          : await widget.repository.openAppSettings();
    } catch (_) {}
    if (!mounted || _retrying) return;
    if (!opened) {
      setState(() {
        _opening = false;
        _failed = true;
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_opening || _retrying) return;
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _leftApp = true;
    } else if (state == AppLifecycleState.resumed && _leftApp) {
      _retryAfterSettings();
    }
  }

  Future<void> _retryAfterSettings() async {
    _retrying = true;
    var result = const LocationAccess(LocationAccessStatus.unavailable);
    try {
      result = await widget.repository.locate(
        request: _serviceOff
            ? LocationRequest.userAction
            : LocationRequest.passive,
      );
    } catch (_) {}
    if (mounted) Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final actionStyle = TextButton.styleFrom(
      foregroundColor: theme.brightness == Brightness.dark
          ? theme.colorScheme.primary
          : Color.lerp(theme.colorScheme.primary, Colors.black, 0.2),
    );
    return AlertDialog(
      title: Text(
        LocationStrings.title.tr(context),
        style: theme.textTheme.titleLarge,
      ),
      content: Text(
        (_failed
                ? LocationStrings.settingsFailed
                : (_serviceOff
                      ? LocationStrings.serviceHint
                      : LocationStrings.permissionHint))
            .tr(context),
      ),
      actions: [
        TextButton(
          style: actionStyle,
          key: const ValueKey('location-settings-cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(LocationStrings.cancel.tr(context)),
        ),
        TextButton(
          style: actionStyle,
          key: const ValueKey('location-settings-open'),
          onPressed: _opening ? null : _openSettings,
          child: _opening
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(
                  (_serviceOff
                          ? LocationStrings.locationSettings
                          : LocationStrings.appSettings)
                      .tr(context),
                ),
        ),
      ],
    );
  }
}
