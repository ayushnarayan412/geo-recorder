import 'dart:async';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';

import 'package:geo_recorder/models/location_point.dart';
import 'package:geo_recorder/models/video_model.dart';

class CameraServiceController extends GetxController {
  late CameraController controller;

  bool isRecording = false;

  late List<CameraDescription> cameras;
  int currentCameraIndex = 0;

  FlashMode _flashMode = FlashMode.off;

  bool get isFlashOn => _flashMode == FlashMode.torch;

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
    // Reset flash state when switching/reinitializing camera.
    _flashMode = FlashMode.off;
    try {
      await controller.setFlashMode(_flashMode);
    } catch (_) {
      // Some devices/cameras may not support flash.
    }
    update();
  }

  Future<void> toggleFlash() async {
    if (!controller.value.isInitialized) return;

    final next = isFlashOn ? FlashMode.off : FlashMode.torch;

    try {
      await controller.setFlashMode(next);
      _flashMode = next;
      update();
    } catch (e) {
      // If flash isn't supported, keep state as-is.
      print("Failed to set flash mode: $e");
    }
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

      // Move the recorded file from the temporary location provided by
      // the camera plugin into a persistent app directory so that
      // Android/iOS do not clean it up automatically.
      final Directory appDir = await getApplicationDocumentsDirectory();
      final Directory videosDir = Directory('${appDir.path}/videos');

      if (!await videosDir.exists()) {
        await videosDir.create(recursive: true);
      }

      final String fileName =
          'video_${DateTime.now().millisecondsSinceEpoch}.mp4';
      final String newPath = '${videosDir.path}/$fileName';

      File savedFile;
      try {
        savedFile = await File(file.path).rename(newPath);
      } on FileSystemException {
        // Fallback in case rename across volumes fails.
        final File tempFile = File(file.path);
        savedFile = await tempFile.copy(newPath);
        await tempFile.delete();
      }

      print("Video saved at: ${savedFile.path}");

      final userId = FirebaseAuth.instance.currentUser?.uid;

      final video = VideoModel(
        path: savedFile.path,
        durationMs: _watch.elapsedMilliseconds,
        points: List<LocationPoint>.from(_points),
        userId: userId,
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
