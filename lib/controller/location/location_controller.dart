import 'dart:async';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import '../../models/location_point.dart';

class LocationController extends GetxController {
  StreamSubscription<Position>? _sub;
  final Stopwatch _stopwatch = Stopwatch();

  final Rx<Position?> currentPosition = Rx(null);
  final List<LocationPoint> recordedPoints = [];

  void start() {
    recordedPoints.clear();
    _stopwatch.reset();
    _stopwatch.start();

    _sub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 2,
      ),
    ).listen((pos) {
      currentPosition.value = pos;

      recordedPoints.add(
        LocationPoint(
          lat: pos.latitude,
          lng: pos.longitude,
          heading: pos.heading,
          millisFromStart: _stopwatch.elapsedMilliseconds,
          speed: pos.speed
        ),
      );
      update();
    });
  }

  void stop() {
    _stopwatch.stop();
    _sub?.cancel();
  }
}