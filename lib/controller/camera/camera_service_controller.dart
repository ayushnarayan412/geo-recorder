import 'dart:async';

import 'package:camera/camera.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';

import 'package:geo_recorder/models/location_point.dart';
import 'package:geo_recorder/models/video_model.dart';

class CameraServiceController extends GetxController {
  late CameraController controller;

  bool isRecording = false;

  late List<CameraDescription> cameras;
  int currentCameraIndex = 0;

  final Stopwatch _watch = Stopwatch();
  final List<LocationPoint> _points = [];
  StreamSubscription<Position>? _posStream;

  @override
  void onInit() {
    super.onInit();
    cameras = Get.find<List<CameraDescription>>();
    _initCamera(cameras[currentCameraIndex]);
  }

  Future<void> _initCamera(CameraDescription camera) async {
    controller = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: true,
    );
    await controller.initialize();
    update();
  }

  Future<void> startRecording() async {
    if (!controller.value.isInitialized) {
      print("Camera not initialized");
      return;
    }

    if (controller.value.isRecordingVideo) {
      print("Already recording");
      return;
    }

    try {
      // ▶ Start video recording
      await controller.startVideoRecording();

      // ⏱ Start stopwatch
      _watch
        ..reset()
        ..start();

      _points.clear();

      _posStream = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
          distanceFilter: 2,
        ),
      ).listen((pos) {
        _points.add(
          LocationPoint(
            lat: pos.latitude,
            lng: pos.longitude,
            millisFromStart: _watch.elapsedMilliseconds,
            heading: pos.heading,
            speed: pos.speed,
          ),
        );
      });

      isRecording = true;
      update();

      print("Recording started");
    } catch (e) {
      print("Failed to start recording: $e");
    }
  }

  Future<void> stopRecording() async {
    if (!controller.value.isRecordingVideo) {
      print("Not recording");
      return;
    }

    try {
      final XFile file = await controller.stopVideoRecording();

      await _posStream?.cancel();
      _posStream = null;

      _watch.stop();

      print("Video saved at: ${file.path}");

      final video = VideoModel(
        path: file.path,
        durationMs: _watch.elapsedMilliseconds,
        points: List<LocationPoint>.from(_points),
      );

      final box = Hive.box<VideoModel>('videos');
      await box.add(video);

      print("Saved to Hive: ${box.length} videos");

      isRecording = false;
      update();
    } catch (e) {
      print("Failed to stop recording: $e");
    }
  }

  Future<void> switchCamera() async {
    if (isRecording || cameras.length < 2) return;

    currentCameraIndex = (currentCameraIndex + 1) % cameras.length;

    await controller.dispose();
    await _initCamera(cameras[currentCameraIndex]);
  }

  @override
  void onClose() {
    _posStream?.cancel();
    controller.dispose();
    super.onClose();
  }
}
