import 'package:geolocator/geolocator.dart';

double distanceBetween({
  required double startLat,
  required double startLng,
  required double endLat,
  required double endLng,
}) {
  return Geolocator.distanceBetween(startLat, startLng, endLat, endLng);
}
