import 'package:camera/camera.dart' show CameraPreview;
import 'package:flutter/material.dart';
import 'package:geo_recorder/controller/camera/camera_service_controller.dart';
import 'package:geo_recorder/controller/location/location_controller.dart';
import 'package:geo_recorder/controller/map/map_controller.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class CameraPage extends StatelessWidget {
  const CameraPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Create once (GetX keeps them alive)
    final camCtrl = Get.put(CameraServiceController());
    final locCtrl = Get.put(LocationController());
    final mapCtrl = Get.put(MapController());

    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [

          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                GetBuilder<CameraServiceController>(
                  builder: (ctrl) {
                    if (!ctrl.controller.value.isInitialized) {
                      return const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      );
                    }
                    return CameraPreview(ctrl.controller);
                  },
                ),


                // Obx(() {
                //   final pos = locCtrl.currentPosition.value;
                //   return Positioned(
                //     top: 40,
                //     left: 20,
                //     child: Container(
                //       padding: const EdgeInsets.all(6),
                //       color: Colors.black54,
                //       child: Text(
                //         pos == null
                //             ? "Speed: --"
                //             : "Speed: ${(pos.speed * 3.6).toStringAsFixed(1)} km/h",
                //         style: const TextStyle(color: Colors.white),
                //       ),
                //     ),
                //   );
                // }),

                Positioned(
                  top: 40,
                  right: 20,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GetBuilder<CameraServiceController>(
                        builder: (ctrl) {
                          return IconButton(
                            icon: Icon(
                              ctrl.isFlashOn
                                  ? Icons.flash_on
                                  : Icons.flash_off,
                              color: Colors.white,
                              size: 30,
                            ),
                            onPressed: ctrl.toggleFlash,
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.cameraswitch,
                          color: Colors.white,
                          size: 30,
                        ),
                        onPressed: camCtrl.switchCamera,
                      ),
                    ],
                  ),
                ),


                Positioned(
                  bottom: 30,
                  child: GetBuilder<CameraServiceController>(
                    builder: (ctrl) {
                      return GestureDetector(
                        onTap: camCtrl.isRecording
                            ? () {
                                camCtrl.stopRecording();
                                mapCtrl.stopTracking();
                              }
                            : () {
                                mapCtrl.startTracking();
                                camCtrl.startRecording();
                              },
                        child: CircleAvatar(
                          radius: 36,
                          backgroundColor:
                              ctrl.isRecording ? Colors.red : Colors.white,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: GetBuilder<MapController>(
              builder: (ctrl) {
                final marker = ctrl.currentMarker;

                return GoogleMap(
                  onMapCreated: ctrl.onMapCreated,
                  initialCameraPosition: CameraPosition(
                    target: marker == null
                        ? const LatLng(20.5937, 78.9629) 
                        : marker.position,
                    zoom: marker == null ? 4 : 16,
                  ),
                  myLocationEnabled: true,
                  myLocationButtonEnabled: true,
                  markers: marker == null ? {} : {marker},
                  polylines: ctrl.polylines,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
