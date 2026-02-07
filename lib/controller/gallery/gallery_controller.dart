import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:geo_recorder/models/video_model.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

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
    videos = _box.values.toList().reversed.toList();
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
}
