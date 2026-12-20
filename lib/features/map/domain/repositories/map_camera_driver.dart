import '../entities/map_camera_pose.dart';

abstract interface class MapCameraDriver {
  Future<void> moveTo(MapCameraPose pose, {required bool animate});
  Future<void> cancelAnimation();
}
