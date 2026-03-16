import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_recorder/controller/gallery/gallery_controller.dart';
import 'package:geo_recorder/models/location_point.dart';
import 'package:geo_recorder/models/video_model.dart';
import 'package:geo_recorder/pages/gallery/gallery.dart';
import 'package:get/get.dart';

/// A lightweight fake of [GalleryController] that avoids Hive and disk access.
class FakeGalleryController extends GalleryController {
  @override
  void onInit() {
    // Skip Hive initialization in tests.
  }

  @override
  void loadVideos() {
    videos = [
      VideoModel(
        path: '/tmp/test_video.mp4',
        durationMs: 1000,
        points: [
          LocationPoint(
            lat: 0,
            lng: 0,
            millisFromStart: 0,
            heading: 0,
            speed: 0,
          ),
        ],
      ),
    ];
    update();
  }

  @override
  Widget getThumbnail(String path) {
    return const ColoredBox(color: Colors.grey);
  }
}

void main() {
  testWidgets('GalleryPage shows videos and search button',
      (WidgetTester tester) async {
    Get.put<GalleryController>(FakeGalleryController());

    await tester.pumpWidget(
      const GetMaterialApp(
        home: GalleryPage(),
      ),
    );

    // Initial pump + GetX build.
    await tester.pumpAndSettle();

    // Verify AppBar title and search icon.
    expect(find.text('Gallery'), findsOneWidget);
    expect(find.byIcon(Icons.search), findsOneWidget);

    // Verify that at least one video tile is shown.
    expect(find.byType(GestureDetector), findsWidgets);
  });

  testWidgets('Tapping search icon opens search dialog',
      (WidgetTester tester) async {
    Get.reset();
    Get.put<GalleryController>(FakeGalleryController());

    await tester.pumpWidget(
      const GetMaterialApp(
        home: GalleryPage(),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();

    expect(find.text('Search by Location'), findsOneWidget);
  });
}

