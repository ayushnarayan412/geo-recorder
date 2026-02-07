import 'package:hive/hive.dart';

part 'location_point.g.dart';

@HiveType(typeId: 1)
class LocationPoint {
  @HiveField(0)
  double lat;

  @HiveField(1)
  double lng;

  @HiveField(2)
  int millisFromStart;

  @HiveField(3)
  double heading;

    @HiveField(4)
  double speed;

  LocationPoint({
    required this.lat,
    required this.lng,
    required this.millisFromStart,
    required this.heading,
    required this.speed,
  });
}
