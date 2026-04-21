import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:flutter_application_peliculas202601/models/models.dart';

class RouteServiceException implements Exception {
  const RouteServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

class RouteService {
  static const String _host = 'router.project-osrm.org';

  static Future<RouteInfo> getDrivingRoute({
    required GeoPoint from,
    required GeoPoint to,
    http.Client? client,
  }) async {
    final httpClient = client ?? http.Client();

    final coordinates =
        '${from.longitude},${from.latitude};${to.longitude},${to.latitude}';
    final uri = Uri.https(_host, '/route/v1/driving/$coordinates', {
      'overview': 'full',
      'geometries': 'geojson',
      'alternatives': 'false',
      'steps': 'false',
    });

    try {
      final response = await httpClient
          .get(uri)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw const RouteServiceException(
          'El servidor de rutas no respondió correctamente.',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map) {
        throw const RouteServiceException(
          'Respuesta inválida del servicio de rutas.',
        );
      }

      final routes = decoded['routes'];
      if (routes is! List || routes.isEmpty) {
        throw const RouteServiceException(
          'No se encontró una ruta para estos puntos.',
        );
      }

      final firstRoute = routes.first;
      if (firstRoute is! Map) {
        throw const RouteServiceException(
          'La ruta retornada tiene un formato inválido.',
        );
      }

      final geometry = firstRoute['geometry'];
      if (geometry is! Map) {
        throw const RouteServiceException(
          'No se recibió la geometría de la ruta.',
        );
      }

      final coordinatesRaw = geometry['coordinates'];
      if (coordinatesRaw is! List || coordinatesRaw.isEmpty) {
        throw const RouteServiceException(
          'No se recibieron coordenadas de la ruta.',
        );
      }

      final points = <GeoPoint>[];
      for (final item in coordinatesRaw) {
        if (item is! List || item.length < 2) continue;

        final longitude = _toDouble(item[0]);
        final latitude = _toDouble(item[1]);
        if (latitude == null || longitude == null) continue;

        points.add(GeoPoint(latitude: latitude, longitude: longitude));
      }

      if (points.length < 2) {
        throw const RouteServiceException(
          'La ruta retornada no contiene puntos suficientes.',
        );
      }

      return RouteInfo(
        points: points,
        distanceMeters: _toDouble(firstRoute['distance']) ?? 0,
        durationSeconds: _toDouble(firstRoute['duration']) ?? 0,
      );
    } on TimeoutException {
      throw const RouteServiceException(
        'Tiempo de espera agotado al consultar la ruta.',
      );
    } on FormatException {
      throw const RouteServiceException(
        'No se pudo interpretar la respuesta del servidor de rutas.',
      );
    } finally {
      if (client == null) {
        httpClient.close();
      }
    }
  }

  static double? _toDouble(dynamic value) {
    final parsed = switch (value) {
      num number => number.toDouble(),
      String text => double.tryParse(text),
      _ => null,
    };

    if (parsed == null || !parsed.isFinite) return null;
    return parsed;
  }
}
