import 'package:flutter/material.dart';
import 'package:geo_recorder/controller/gallery/gallery_controller.dart';
import 'package:geo_recorder/models/video_model.dart';
import 'package:geo_recorder/pages/video_player/video_player_page.dart';
import 'package:get/get.dart';

class GalleryPage extends StatelessWidget {
  const GalleryPage({super.key});

  void _showSearchDialog(BuildContext context) {
  final TextEditingController controller = TextEditingController();

  Get.dialog(
    AlertDialog(
      title: const Text("Search by Location"),
      content: TextField(
        controller: controller,
        decoration: const InputDecoration(
          hintText: "Enter location to search",
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text("Cancel"),
        ),
        TextButton(
          onPressed: () {
            final place = controller.text.trim();
            if (place.isNotEmpty) {
              Get.find<GalleryController>().filterByPlace(place);
            }
            Get.back();
          },
          child: const Text("Search"),
        ),
      ],
    ),
  );
}

  void _showDeleteDialog(
    BuildContext context,
    GalleryController controller,
    VideoModel video,
  ) {
    Get.dialog(
      AlertDialog(
        title: const Text("Delete Video"),
        content: const Text(
          "Are you sure you want to delete this video?",
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back(); // close dialog
            },
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              controller.deleteVideo(video);
              Get.back();
            },
            child: const Text(
              "Delete",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _showRenameDialog(
    BuildContext context,
    GalleryController controller,
    VideoModel video,
  ) {
    final TextEditingController nameController = TextEditingController();

    nameController.text = video.path.split("/").last.replaceAll(".mp4", "");

    Get.dialog(
      AlertDialog(
        title: const Text("Rename Video"),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(
            hintText: "Enter new name",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
            },
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              final newName = nameController.text.trim();
              if (newName.isNotEmpty) {
                controller.renameVideo(video, newName);
              }
              Get.back();
            },
            child: const Text("Rename"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<GalleryController>();
    controller.loadVideos();
    //print("Gallery refreshed: ${controller.videos.length}");
    return Scaffold(
      appBar: AppBar(
  title: const Text("Gallery"),
  actions: [
    IconButton(
      icon: const Icon(Icons.search),
      onPressed: () {
        _showSearchDialog(context);
      },
    ),
  ],
),
      //appBar: AppBar(title: const Text("Gallery")),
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
                    Get.to(() => PlaybackPage(
                          videoPath: video.path,
                          points: video.points,
                        ));
                  },
                  child: GestureDetector(
                    onTap: () {
                      Get.to(() => PlaybackPage(
                            videoPath: video.path,
                            points: video.points,
                          ));
                    },
                    child: Stack(
                      children: [
                        /// Thumbnail
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: controller.getThumbnail(video.path),
                        ),

                        /// Play Icon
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

                        /// THREE DOT MENU
                        Positioned(
                          top: 5,
                          right: 5,
                          child: PopupMenuButton<String>(
                            icon: const Icon(Icons.more_vert,
                                color: Colors.white),
                            onSelected: (value) {
                              if (value == "delete") {
                                _showDeleteDialog(context, controller, video);
                              }

                              if (value == "rename") {
                                _showRenameDialog(context, controller, video);
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: "rename",
                                child: Text("Rename"),
                              ),
                              const PopupMenuItem(
                                value: "delete",
                                child: Text("Delete"),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ));
            },
          );
        },
      ),
    );
  }
}
