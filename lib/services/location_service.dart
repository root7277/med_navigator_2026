import 'package:location/location.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class LocationService {
  Location location = Location();

  Future<LatLng?> getCurrentPosition() async {
    bool serviceEnabled = await location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();
      if (!serviceEnabled) return null;
    }

    PermissionStatus permission = await location.hasPermission();
    if (permission == PermissionStatus.denied) {
      permission = await location.requestPermission();
      if (permission != PermissionStatus.granted) return null;
    }

    LocationData data = await location.getLocation();
    if (data.latitude == null || data.longitude == null) return null;

    return LatLng(data.latitude!, data.longitude!);
  }
}
