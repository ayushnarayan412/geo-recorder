import 'dart:async';
import 'dart:ui';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapController extends GetxController {
  GoogleMapController? mapController;

  Position? currentPosition;

  Marker? currentMarker;

  final List<LatLng> _pathPoints = [];

  final Set<Polyline> polylines = {};

  StreamSubscription<Position>? _posStream;

  bool isTracking = false;


  @override
  void onInit() {
    super.onInit();
    _fetchCurrentLocation();
  }

  Future<void> _fetchCurrentLocation() async {
    final pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    _updateMarker(pos);
  }


  void startTracking() {
    if (isTracking) return;

    isTracking = true;
    _pathPoints.clear();
    polylines.clear();

    _posStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 3,
      ),
    ).listen((pos) {
      _updateMarker(pos);

      _pathPoints.add(
        LatLng(pos.latitude, pos.longitude),
      );

      polylines.clear();
      polylines.add(
        Polyline(
          polylineId: const PolylineId("route"),
          color: const Color(0xFF2196F3),
          width: 5,
          points: List.from(_pathPoints),
        ),
      );

      update();
    });
  }

  void stopTracking() {
    _posStream?.cancel();
    _posStream = null;
    isTracking = false;
  }


  void _updateMarker(Position pos) {
    currentPosition = pos;

    final latLng = LatLng(pos.latitude, pos.longitude);

    currentMarker = Marker(
      markerId: const MarkerId("current"),
      position: latLng,
    );

    mapController?.animateCamera(
      CameraUpdate.newLatLng(latLng),
    );

    update();
  }

  void onMapCreated(GoogleMapController controller) {
    mapController = controller;

    if (currentPosition != null) {
      controller.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(
            currentPosition!.latitude,
            currentPosition!.longitude,
          ),
          16,
        ),
      );
    }
  }

  @override
  void onClose() {
    stopTracking();
    super.onClose();
  }
}
