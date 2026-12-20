import 'package:roadik/features/map/domain/entities/map_camera_pose.dart';
import 'package:roadik/features/map/domain/repositories/map_camera_driver.dart';
import 'package:roadik/features/map/presentation/controllers/map_camera_controller.dart';

class TestMapCameraDriver implements MapCameraDriver {
  final moves = <MapCameraPose>[];
  MapCameraController? controller;
  bool reportsCamera = true;
  bool fails = false;
  int cancellations = 0;

  @override
  Future<void> moveTo(MapCameraPose pose, {required bool animate}) async {
    if (fails) throw StateError('Camera unavailable');
    moves.add(pose);
    if (reportsCamera) controller?.cameraChanged(pose);
  }

  @override
  Future<void> cancelAnimation() async => cancellations++;
}
