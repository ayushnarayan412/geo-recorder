import 'package:flutter/material.dart';
import 'package:geo_recorder/controller/gallery/gallery_controller.dart';
import 'package:geo_recorder/pages/video_player/video_player_page.dart';
import 'package:get/get.dart';

class GalleryPage extends StatelessWidget {
  const GalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<GalleryController>();
    controller.loadVideos();
    print("Gallery refreshed: ${controller.videos.length}");
    return Scaffold(
      
      appBar: AppBar(title: const Text("Gallery")),
      body: GetBuilder<GalleryController>(
        builder: (_) {
          if (controller.videos.isEmpty) {
            return const Center(child: Text("No videos recorded yet"));
          }

          return GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 0.7,
            ),
            itemCount: controller.videos.length,
            itemBuilder: (context, index) {
              final video = controller.videos[index];

              return GestureDetector(
                onTap: () {
                  Get.to(() => PlaybackPage(videoPath: video.path, points: video.points,));
                },
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: controller.getThumbnail(video.path),
                    ),

           
                    const Positioned.fill(
                      child: Align(
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.play_circle_fill,
                          size: 48,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
