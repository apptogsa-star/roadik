import '../domain/entities/map_camera_pose.dart';
import '../domain/entities/map_filter_result.dart';

/// Owned by the main navigation shell. Survives map widget recreation, but
/// never persists GPS coordinates or filters to disk or another login session.
class MapViewSession {
  MapCameraPose? camera;
  MapFilterResult? filters;
}
