import 'package:flutter/material.dart';
import 'package:geo_recorder/controller/playback/playback_controller.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:video_player/video_player.dart';

import '../../models/location_point.dart';

class PlaybackPage extends StatelessWidget {
  final String videoPath;
  final List<LocationPoint> points;

  const PlaybackPage({
    required this.videoPath,
    required this.points,
    super.key,
  });

  String _format(Duration d) {
    return "${d.inMinutes.remainder(60).toString().padLeft(2, '0')}:"
        "${d.inSeconds.remainder(60).toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.put(
      PlaybackController(
        videoPath: videoPath,
        points: points,
      ),
    );

    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [

          Expanded(
            child: GetBuilder<PlaybackController>(
              builder: (_) {
                if (!ctrl.isReady) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                return GestureDetector(
                  onTap: ctrl.toggleControls,
                  child: Stack(
                    children: [
                      /// DOUBLE TAP ZONES
Row(
  children: [
    /// LEFT HALF → REWIND 10s
    Expanded(
      child: GestureDetector(
        onDoubleTap: ctrl.rewind10,
        child: Container(color: Colors.transparent),
      ),
    ),

    /// RIGHT HALF → FORWARD 10s
    Expanded(
      child: GestureDetector(
        onDoubleTap: ctrl.forward10,
        child: Container(color: Colors.transparent),
      ),
    ),
  ],
),
                      Center(
                        child: AspectRatio(
                          aspectRatio: ctrl.videoCtrl.value.aspectRatio,
                          child: VideoPlayer(ctrl.videoCtrl),
                        ),
                      ),

                      if (ctrl.showControls)
                        Align(
                          alignment: Alignment.center,
                          child: IconButton(
                            iconSize: 60,
                            color: Colors.white,
                            icon: Icon(
                              ctrl.isPlaying
                                  ? Icons.pause_circle_filled
                                  : Icons.play_circle_fill,
                            ),
                            onPressed: ctrl.togglePlay,
                          ),
                        ),

        
                      if (ctrl.showControls)
                        Positioned(
                          bottom: 40,
                          left: 10,
                          right: 10,
                          child: Slider(
                            value: ctrl.currentPosition.inMilliseconds
                                .toDouble()
                                .clamp(0,
                                    ctrl.totalDuration.inMilliseconds.toDouble()),
                            max: ctrl.totalDuration.inMilliseconds.toDouble(),
                            onChanged: (value) {
                              ctrl.seek(
                                Duration(milliseconds: value.toInt()),
                              );
                            },
                          ),
                        ),

         
                      if (ctrl.showControls)
                        Positioned(
                          bottom: 10,
                          left: 12,
                          right: 12,
                          child: Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _format(ctrl.currentPosition),
                                style: const TextStyle(color: Colors.white),
                              ),
                              Text(
                                _format(ctrl.totalDuration),
                                style: const TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),

   
          Expanded(
            child: GetBuilder<PlaybackController>(
              builder: (_) {
                return GoogleMap(
                  onMapCreated: ctrl.onMapCreated,
                  onTap: ctrl.onMapTap,
                  initialCameraPosition: CameraPosition(
                    target: LatLng(
                      points.first.lat,
                      points.first.lng,
                    ),
                    zoom: 16,
                  ),
                  polylines: ctrl.polylines,
                  markers: ctrl.currentMarker == null
                      ? {}
                      : {ctrl.currentMarker!},
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
