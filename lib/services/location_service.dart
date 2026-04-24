import 'package:adhan/adhan.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

typedef LocationResult = ({Coordinates coords, String label, String timezoneId});

class LocationService {
  Future<LocationResult?> resolveAuto() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return null;
    }
    if (permission == LocationPermission.deniedForever) return null;

    final pos = await Geolocator.getCurrentPosition();
    final coords = Coordinates(pos.latitude, pos.longitude);
    String label = '${pos.latitude.toStringAsFixed(2)}, ${pos.longitude.toStringAsFixed(2)}';
    try {
      final places = await placemarkFromCoordinates(pos.latitude, pos.longitude);
      if (places.isNotEmpty) {
        final p = places.first;
        final parts = <String>[
          if ((p.locality ?? '').isNotEmpty) p.locality!,
          if ((p.subAdministrativeArea ?? '').isNotEmpty) p.subAdministrativeArea!,
          if ((p.country ?? '').isNotEmpty) p.country!,
        ];
        if (parts.isNotEmpty) label = parts.join(', ');
      }
    } catch (_) {}

    String tzId = 'UTC';
    try {
      tzId = await FlutterTimezone.getLocalTimezone();
    } catch (_) {}

    return (coords: coords, label: label, timezoneId: tzId);
  }

  Future<LocationResult?> geocodeCity(String query) async {
    final list = await locationFromAddress(query);
    if (list.isEmpty) return null;
    final l = list.first;
    final coords = Coordinates(l.latitude, l.longitude);
    String tzId = 'UTC';
    try {
      tzId = await FlutterTimezone.getLocalTimezone();
    } catch (_) {}
    return (coords: coords, label: query.trim(), timezoneId: tzId);
  }
}
