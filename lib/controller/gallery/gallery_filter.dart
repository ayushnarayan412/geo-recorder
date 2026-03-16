import 'dart:io';

import 'package:geolocator/geolocator.dart';

import '../../models/video_model.dart';

/// Returns videos whose any recorded point lies within [radiusMeters]
/// of the target latitude/longitude.
List<VideoModel> filterVideosByCoordinates({
  required Iterable<VideoModel> videos,
  required double targetLat,
  required double targetLng,
  double radiusMeters = 1000,
}) {
  return videos.where((video) {
    if (!File(video.path).existsSync()) return false;
    if (video.points.isEmpty) return false;

    return video.points.any((point) {
      final distance = Geolocator.distanceBetween(
        targetLat,
        targetLng,
        point.lat,
        point.lng,
      );
      return distance <= radiusMeters;
    });
  }).toList();
}

