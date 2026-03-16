import 'package:flutter_test/flutter_test.dart';
import 'package:geo_recorder/models/location_point.dart';

void main() {
  group('LocationPoint', () {
    test('stores all fields correctly', () {
      final point = LocationPoint(
        lat: 12.34,
        lng: 56.78,
        millisFromStart: 1234,
        heading: 90.0,
        speed: 3.5,
      );

      expect(point.lat, 12.34);
      expect(point.lng, 56.78);
      expect(point.millisFromStart, 1234);
      expect(point.heading, 90.0);
      expect(point.speed, 3.5);
    });
  });
}

