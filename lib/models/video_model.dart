import 'package:hive/hive.dart';
import 'location_point.dart';

part 'video_model.g.dart';

@HiveType(typeId: 0)
class VideoModel extends HiveObject {
  @HiveField(0)
  String path;

  @HiveField(1)
  int durationMs;

  @HiveField(2)
  List<LocationPoint> points;

  /// Local association to the signed-in Firebase user.
  /// This keeps videos separated per user on the same device without
  /// requiring Firebase Storage.
  @HiveField(3)
  String? userId;

  VideoModel({
    required this.path,
    required this.durationMs,
    required this.points,
    this.userId,
  });
}
