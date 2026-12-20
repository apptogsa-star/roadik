import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' as mapbox;
import '../../domain/entities/map_camera_pose.dart';
import '../../domain/repositories/map_camera_driver.dart';

class MapboxCameraDriver implements MapCameraDriver {
  const MapboxCameraDriver(this.map);
  final mapbox.MapboxMap map;

  static MapCameraPose poseOf(mapbox.CameraState state) => MapCameraPose(
    latitude: state.center.coordinates.lat.toDouble(),
    longitude: state.center.coordinates.lng.toDouble(),
    zoom: state.zoom,
    bearing: state.bearing,
    pitch: state.pitch,
  );

  static mapbox.CameraOptions optionsFor(MapCameraPose pose) =>
      mapbox.CameraOptions(
        center: mapbox.Point(
          coordinates: mapbox.Position(pose.longitude, pose.latitude),
        ),
        zoom: pose.zoom,
        bearing: pose.bearing,
        pitch: pose.pitch,
        padding: mapbox.MbxEdgeInsets(top: 0, left: 0, bottom: 0, right: 0),
      );

  @override
  Future<void> moveTo(MapCameraPose pose, {required bool animate}) => animate
      ? map.flyTo(optionsFor(pose), mapbox.MapAnimationOptions(duration: 600))
      : map.setCamera(optionsFor(pose));

  @override
  Future<void> cancelAnimation() => map.cancelCameraAnimation();
}
