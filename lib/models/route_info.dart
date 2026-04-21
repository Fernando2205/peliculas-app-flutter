import 'package:flutter_application_peliculas202601/models/geo_point.dart';

class RouteInfo {
  const RouteInfo({
    required this.points,
    required this.distanceMeters,
    required this.durationSeconds,
  });

  final List<GeoPoint> points;
  final double distanceMeters;
  final double durationSeconds;
}
