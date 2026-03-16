import 'package:flutter_test/flutter_test.dart';
import 'package:geo_recorder/controller/playback/playback_utils.dart';
import 'package:geo_recorder/models/location_point.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

void main() {
  group('Playback utils', () {
    test('findPointIndexForTime returns correct index', () {
      final points = [
        LocationPoint(
          lat: 0,
          lng: 0,
          millisFromStart: 0,
          heading: 0,
          speed: 0,
        ),
        LocationPoint(
          lat: 0,
          lng: 0,
          millisFromStart: 1000,
          heading: 0,
          speed: 0,
        ),
        LocationPoint(
          lat: 0,
          lng: 0,
          millisFromStart: 2000,
          heading: 0,
          speed: 0,
        ),
      ];

      expect(findPointIndexForTime(points, -1), 0);
      expect(findPointIndexForTime(points, 0), 0);
      expect(findPointIndexForTime(points, 500), 0);
      expect(findPointIndexForTime(points, 1000), 1);
      expect(findPointIndexForTime(points, 1500), 1);
      expect(findPointIndexForTime(points, 2500), 2);
    });

    test('findClosestPointToTap returns nearest point index', () {
      final points = [
        LocationPoint(
          lat: 10.0,
          lng: 20.0,
          millisFromStart: 0,
          heading: 0,
          speed: 0,
        ),
        LocationPoint(
          lat: 10.001,
          lng: 20.001,
          millisFromStart: 1000,
          heading: 0,
          speed: 0,
        ),
        LocationPoint(
          lat: 10.01,
          lng: 20.01,
          millisFromStart: 2000,
          heading: 0,
          speed: 0,
        ),
      ];

      // Dummy distance function that uses simple squared distance so we
      // don't depend on Geolocator in this pure unit test.
      double fakeDistance(
        double lat1,
        double lng1,
        double lat2,
        double lng2,
      ) {
        final dx = lat1 - lat2;
        final dy = lng1 - lng2;
        return (dx * dx + dy * dy).abs();
      }

      final index1 = findClosestPointToTap(
        points,
        const LatLng(10.001, 20.001), // exactly matches second point
        fakeDistance,
      );
      final index2 = findClosestPointToTap(
        points,
        const LatLng(10.01, 20.01), // exactly matches third point
        fakeDistance,
      );

      expect(index1, 1);
      expect(index2, 2);
    });
  });
}

