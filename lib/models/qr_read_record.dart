import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_application_peliculas202601/models/geo_point.dart';
import 'package:flutter_application_peliculas202601/models/qr_movie_payload.dart';

class QrReadRecord {
  const QrReadRecord({
    required this.id,
    required this.payload,
    required this.generatedAt,
    required this.readAt,
    required this.readerLocation,
    required this.rawPayload,
  });

  final String id;
  final QrMoviePayload payload;
  final String generatedAt;
  final String readAt;
  final GeoPoint readerLocation;
  final String rawPayload;

  GeoPoint get generatorLocation => payload.geoPoint;

  DateTime? get generatedAtDate => QrMoviePayload.parseDateTime(generatedAt);

  DateTime? get readAtDate => QrMoviePayload.parseDateTime(readAt);

  double get distanceInMeters =>
      _haversineMeters(generatorLocation, readerLocation);

  Map<String, dynamic> toMap() => {
    'id': id,
    'payload': payload.toMap(),
    'generatedAt': generatedAt,
    'readAt': readAt,
    'readerGeo': readerLocation.toCsvString(),
    'rawPayload': rawPayload,
  };

  String toJsonString() => jsonEncode(toMap());

  factory QrReadRecord.fromRaw(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map) {
      throw const FormatException(
        'No se pudo interpretar el registro del historial de lecturas.',
      );
    }

    return QrReadRecord.fromMap(Map<String, dynamic>.from(decoded));
  }

  factory QrReadRecord.fromMap(Map<String, dynamic> json) {
    final payloadJson = json['payload'];
    if (payloadJson is! Map) {
      throw const FormatException(
        'El historial no contiene un payload válido.',
      );
    }

    final payload = QrMoviePayload.fromMap(
      Map<String, dynamic>.from(payloadJson),
    );
    final generatedAt = (json['generatedAt'] ?? payload.fechaHora)
        .toString()
        .trim();
    final readAt = (json['readAt'] ?? '').toString().trim();
    final readerGeo = (json['readerGeo'] ?? '').toString().trim();

    if (generatedAt.isEmpty || readAt.isEmpty || readerGeo.isEmpty) {
      throw const FormatException('El historial contiene datos incompletos.');
    }

    final readerLocation = GeoPoint.fromCsv(readerGeo);

    return QrReadRecord(
      id: (json['id'] ?? '').toString().trim(),
      payload: payload,
      generatedAt: generatedAt,
      readAt: readAt,
      readerLocation: readerLocation,
      rawPayload: (json['rawPayload'] ?? '').toString(),
    );
  }

  factory QrReadRecord.fromScan({
    required QrMoviePayload payload,
    required GeoPoint readerLocation,
    required DateTime scannedAt,
    required String rawPayload,
  }) {
    return QrReadRecord(
      id: scannedAt.microsecondsSinceEpoch.toString(),
      payload: payload,
      generatedAt: payload.fechaHora,
      readAt: QrMoviePayload.formatDateTime(scannedAt),
      readerLocation: readerLocation,
      rawPayload: rawPayload,
    );
  }

  static double _haversineMeters(GeoPoint from, GeoPoint to) {
    const earthRadiusMeters = 6371000.0;

    final dLat = _toRadians(to.latitude - from.latitude);
    final dLng = _toRadians(to.longitude - from.longitude);
    final lat1 = _toRadians(from.latitude);
    final lat2 = _toRadians(to.latitude);

    final haversine =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(lat1) * math.cos(lat2) * math.pow(math.sin(dLng / 2), 2);

    final arc = 2 * math.asin(math.sqrt(haversine));
    return earthRadiusMeters * arc;
  }

  static double _toRadians(double value) => value * (math.pi / 180.0);
}
