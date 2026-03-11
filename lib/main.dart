import 'package:camera/camera.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:geo_recorder/auth_services/auth_checker.dart';
import 'package:geo_recorder/controller/gallery/gallery_controller.dart';
import 'package:geo_recorder/firebase_options.dart';
import 'package:geo_recorder/models/location_point.dart';
import 'package:geo_recorder/models/video_model.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

late final List<CameraDescription> cameras;
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await Hive.initFlutter();
  Hive.registerAdapter(VideoModelAdapter());
  Hive.registerAdapter(LocationPointAdapter());
  await Hive.openBox<VideoModel>('videos');
  // Initialize GetX + Hive
  Get.put(GalleryController());
  cameras = await availableCameras();
  runApp(MainApp(cameras: cameras));
}

class MainApp extends StatelessWidget {
   final List<CameraDescription> cameras;

  const MainApp({super.key, required this.cameras});

  @override
  Widget build(BuildContext context) {
    Get.put<List<CameraDescription>>(cameras);
    return  GetMaterialApp(
        title: 'Geotagged video recorder',
        debugShowCheckedModeBanner: false,
        home: AuthChecker());
  }
}
