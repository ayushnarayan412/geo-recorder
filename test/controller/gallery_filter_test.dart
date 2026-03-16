import 'package:flutter_test/flutter_test.dart';
import 'package:geo_recorder/controller/gallery/gallery_filter.dart';
import 'package:geo_recorder/models/location_point.dart';
import 'package:geo_recorder/models/video_model.dart';
import 'dart:io';

void main() {
  group('Gallery filter by coordinates', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('gallery_filter_test');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('returns only videos with files and points within radius', () async {
      final inFile = File('${tempDir.path}/in.mp4')..writeAsBytesSync([]);
      final outFile = File('${tempDir.path}/out.mp4')..writeAsBytesSync([]);

      final targetLat = 10.0;
      final targetLng = 20.0;

      final videos = [
        VideoModel(
          path: inFile.path,
          durationMs: 1000,
          points: [
            LocationPoint(
              lat: targetLat,
              lng: targetLng,
              millisFromStart: 0,
              heading: 0,
              speed: 0,
            ),
          ],
        ),
        VideoModel(
          path: outFile.path,
          durationMs: 1000,
          points: [
            LocationPoint(
              lat: targetLat + 1.0,
              lng: targetLng + 1.0,
              millisFromStart: 0,
              heading: 0,
              speed: 0,
            ),
          ],
        ),
      ];

      final filtered = filterVideosByCoordinates(
        videos: videos,
        targetLat: targetLat,
        targetLng: targetLng,
        radiusMeters: 500, // ~0.5km
      );

      expect(filtered.length, 1);
      expect(filtered.first.path, inFile.path);
    });
  });
}

