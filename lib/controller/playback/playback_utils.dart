import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../models/location_point.dart';

/// Find the index of the last point whose [millisFromStart] is less than
/// or equal to [targetMs]. Assumes [points] are ordered by time.
int findPointIndexForTime(List<LocationPoint> points, int targetMs) {
  if (points.isEmpty) return -1;

  int low = 0;
  int high = points.length - 1;
  int bestIndex = 0;

  while (low <= high) {
    final int mid = (low + high) >> 1;
    final int midMs = points[mid].millisFromStart;

    if (midMs == targetMs) {
      bestIndex = mid;
      break;
    } else if (midMs < targetMs) {
      bestIndex = mid;
      low = mid + 1;
    } else {
      high = mid - 1;
    }
  }

  return bestIndex;
}

/// Find the index of the point that is closest to the tapped map position.
/// Returns -1 if [points] is empty.
int findClosestPointToTap(
  List<LocationPoint> points,
  LatLng tappedPosition,
  double Function(double, double, double, double) distanceFn,
) {
  if (points.isEmpty) return -1;

  double bestDistance = double.infinity;
  int bestIndex = -1;

  for (int i = 0; i < points.length; i++) {
    final p = points[i];
    final distance = distanceFn(
      tappedPosition.latitude,
      tappedPosition.longitude,
      p.lat,
      p.lng,
    );

    if (distance < bestDistance) {
      bestDistance = distance;
      bestIndex = i;
    }
  }

  return bestIndex;
}

