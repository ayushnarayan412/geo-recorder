import 'package:flutter_test/flutter_test.dart';
import 'package:geo_recorder/models/location_point.dart';
import 'package:geo_recorder/models/video_model.dart';

void main() {
  group('VideoModel', () {
    test('stores path, duration and points', () {
      final points = [
        LocationPoint(
          lat: 10.0,
          lng: 20.0,
          millisFromStart: 0,
          heading: 0.0,
          speed: 0.0,
        ),
        LocationPoint(
          lat: 10.1,
          lng: 20.1,
          millisFromStart: 1000,
          heading: 10.0,
          speed: 1.0,
        ),
      ];

      final video = VideoModel(
        path: '/tmp/test_video.mp4',
        durationMs: 1000,
        points: points,
        userId: 'uid_123',
      );

      expect(video.path, '/tmp/test_video.mp4');
      expect(video.durationMs, 1000);
      expect(video.points.length, 2);
      expect(video.points.first.lat, 10.0);
      expect(video.points.last.millisFromStart, 1000);
      expect(video.userId, 'uid_123');
    });
  });
}

