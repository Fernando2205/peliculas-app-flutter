import 'package:geolocator/geolocator.dart';

import 'package:flutter_application_peliculas202601/models/geo_point.dart';

class LocationServiceException implements Exception {
  const LocationServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

class LocationService {
  static Future<GeoPoint> getCurrentLocation() async {
    final isEnabled = await Geolocator.isLocationServiceEnabled();
    if (!isEnabled) {
      throw const LocationServiceException(
        'Activa el GPS para poder obtener la ubicación.',
      );
    }

    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw const LocationServiceException(
        'No se otorgó permiso de ubicación. Es necesario para continuar.',
      );
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationServiceException(
        'El permiso de ubicación está bloqueado. Habilítalo desde ajustes del sistema.',
      );
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );

    return GeoPoint(latitude: position.latitude, longitude: position.longitude);
  }
}
