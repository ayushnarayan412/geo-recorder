import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:video_player/video_player.dart';

import '../../models/location_point.dart';
import 'playback_utils.dart';

class PlaybackController extends GetxController {
  late VideoPlayerController videoCtrl;

  final String videoPath;
  final List<LocationPoint> points;

  PlaybackController({
    required this.videoPath,
    required this.points,
  });

  GoogleMapController? mapController;

  Marker? currentMarker;
  final Set<Polyline> polylines = {};

  bool isReady = false;
  bool isPlaying = true;

  bool showControls = true;

  Duration currentPosition = Duration.zero;
  Duration totalDuration = Duration.zero;

  Timer? _hideTimer;

  /// Find and update the map marker to match the current video playback time.
  void _updateMarkerForCurrentTime() {
    if (points.isEmpty) return;

    final int targetMs = currentPosition.inMilliseconds;

    final index = findPointIndexForTime(points, targetMs);
    if (index < 0) return;

    final point = points[index];
    final latLng = LatLng(point.lat, point.lng);

    currentMarker = Marker(
      markerId: const MarkerId("current"),
      position: latLng,
    );

    mapController?.animateCamera(
      CameraUpdate.newLatLng(latLng),
    );
  }

  /// Handle taps on the map: jump the video to the closest point
  /// along the recorded path near the tapped location.
  void onMapTap(LatLng tappedPosition) {
    if (points.isEmpty) return;

    const double maxTapDistanceMeters = 100; // ignore taps far from the path

    final bestIndex = findClosestPointToTap(
      points,
      tappedPosition,
      Geolocator.distanceBetween,
    );

    if (bestIndex == -1) {
      return;
    }

    final closestPoint = points[bestIndex];
    final tapDistance = Geolocator.distanceBetween(
      tappedPosition.latitude,
      tappedPosition.longitude,
      closestPoint.lat,
      closestPoint.lng,
    );

    if (tapDistance > maxTapDistanceMeters) {
      // Tap was not close enough to the recorded path.
      return;
    }

    final targetPoint = points[bestIndex];
    final targetDuration =
        Duration(milliseconds: targetPoint.millisFromStart.clamp(0, totalDuration.inMilliseconds));

    videoCtrl.seekTo(targetDuration);
    currentPosition = targetDuration;
    _updateMarkerForCurrentTime();
    update();
  }

  @override
  void onInit() {
    super.onInit();
    _initVideo();
    _initMapPath();
  }

  Future<void> _initVideo() async {
    videoCtrl = VideoPlayerController.file(File(videoPath));
    await videoCtrl.initialize();

    totalDuration = videoCtrl.value.duration;

    videoCtrl.addListener(_videoListener);

    videoCtrl.play();
    _startHideTimer();

    isReady = true;
    update();
  }

  void _videoListener() {
    if (!videoCtrl.value.isInitialized) return;

    currentPosition = videoCtrl.value.position;
    _updateMarkerForCurrentTime();
    update();
  }

  void togglePlay() {
    if (videoCtrl.value.isPlaying) {
      videoCtrl.pause();
      isPlaying = false;
    } else {
      videoCtrl.play();
      isPlaying = true;
      _startHideTimer();
    }
    update();
  }

  void seek(Duration position) {
    videoCtrl.seekTo(position);
    currentPosition = position;
    _updateMarkerForCurrentTime();
    update();
  }

  void toggleControls() {
    showControls = !showControls;
    update();

    if (showControls) {
      _startHideTimer();
    }
  }

  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 2), () {
      showControls = false;
      update();
    });
  }

  void _initMapPath() {
    if (points.isEmpty) return;

    polylines.add(
      Polyline(
        polylineId: const PolylineId("route"),
        color: const Color(0xFF2196F3),
        width: 5,
        points: points.map((p) => LatLng(p.lat, p.lng)).toList(),
      ),
    );

    currentMarker = Marker(
      markerId: const MarkerId("current"),
      position: LatLng(points.first.lat, points.first.lng),
    );
  }

  void onMapCreated(GoogleMapController controller) {
    mapController = controller;

    if (points.isNotEmpty) {
      controller.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(points.first.lat, points.first.lng),
          16,
        ),
      );
    }
  }

  @override
  void onClose() {
    videoCtrl.removeListener(_videoListener);
    videoCtrl.dispose();
    _hideTimer?.cancel();
    super.onClose();
  }

  void forward10() {
    final current = videoCtrl.value.position;
    final max = videoCtrl.value.duration;

    final newPosition = current + const Duration(seconds: 10);

    if (newPosition < max) {
      videoCtrl.seekTo(newPosition);
    } else {
      videoCtrl.seekTo(max);
    }
  }

  void rewind10() {
    final current = videoCtrl.value.position;

    final newPosition = current - const Duration(seconds: 10);

    if (newPosition > Duration.zero) {
      videoCtrl.seekTo(newPosition);
    } else {
      videoCtrl.seekTo(Duration.zero);
    }
  }
}
