import 'dart:io';
import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geo_recorder/models/video_model.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

import 'gallery_filter.dart';

class GalleryController extends GetxController {
  List<VideoModel> videos = [];
  late Box<VideoModel> _box;

  @override
  void onInit() async {
    super.onInit();
    _box = await Hive.openBox<VideoModel>('videos');
    loadVideos();
  }

  void loadVideos() {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;

    // If a user is logged in, migrate legacy videos (without userId)
    // to the current user so they don't disappear after enabling per-user mode.
    if (currentUserId != null) {
      for (final video in _box.values) {
        if (video.userId == null) {
          video.userId = currentUserId;
          // Fire-and-forget; we don't need to block the UI.
          // ignore: unawaited_futures
          video.save();
        }
      }
    }

    // Only show videos whose underlying file still exists on disk.
    videos = _box.values
        .where((video) => File(video.path).existsSync())
        .where((video) =>
            currentUserId == null ? true : video.userId == currentUserId)
        .toList()
        .reversed
        .toList();
    update();
  }

  Future<void> addVideo(VideoModel video) async {
    await _box.add(video);
    loadVideos();
  }

  Future<void> deleteVideo(VideoModel video) async {
    final file = File(video.path);
    if (await file.exists()) {
      await file.delete();
    }
    await video.delete();
    loadVideos();
  }

  Future<void> renameVideo(VideoModel video, String newName) async {
    final file = File(video.path);

    if (!await file.exists()) return;

    final directory = file.parent.path;
    final newPath = "$directory/$newName.mp4";

    final renamedFile = await file.rename(newPath);

    video.path = renamedFile.path;
    await video.save();

    loadVideos();
  }

  final Map<String, Widget> _thumbCache = {};

  Widget getThumbnail(String path) {
    if (_thumbCache.containsKey(path)) {
      return _thumbCache[path]!;
    }

    final widget = FutureBuilder<Uint8List?>(
      future: _generateThumbnail(path),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.data == null) {
          return Container(
            color: Colors.grey.shade300,
            child: const Center(
              child: Icon(Icons.videocam_off, size: 40),
            ),
          );
        }
        return Image.memory(
          snapshot.data!,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
        );
      },
    );

    _thumbCache[path] = widget;
    return widget;
  }

  Future<Uint8List?> _generateThumbnail(String path) async {
    if (!File(path).existsSync()) return null;

    return await VideoThumbnail.thumbnailData(
      video: path,
      imageFormat: ImageFormat.JPEG,
      maxHeight: 200,
      quality: 75,
    );
  }

  Future<void> filterByPlace(String place) async {
    try {
      final currentUserId = FirebaseAuth.instance.currentUser?.uid;
      if (place.trim().isEmpty) {
        Fluttertoast.showToast(msg: "Please enter a location");
        return;
      }

      final locations = await locationFromAddress(place);

      if (locations.isEmpty) {
        Fluttertoast.showToast(msg: "Location not found");
        return;
      }

      final targetLat = locations.first.latitude;
      final targetLng = locations.first.longitude;

      final filteredVideos = filterVideosByCoordinates(
        videos: _box.values.where(
          (v) => currentUserId == null ? true : v.userId == currentUserId,
        ),
        targetLat: targetLat,
        targetLng: targetLng,
        radiusMeters: 1000,
      );

      if (filteredVideos.isEmpty) {
        Fluttertoast.showToast(msg: "No videos found near this location");
        return;
      }

      videos = filteredVideos.reversed.toList();
      update();
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Error finding location: ${e.toString()}",
      );
    }
  }
}
