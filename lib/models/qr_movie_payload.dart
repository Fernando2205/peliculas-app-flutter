import 'dart:convert';

import 'package:flutter_application_peliculas202601/models/geo_point.dart';

class QrMoviePayload {
  const QrMoviePayload({
    required this.id,
    required this.originalLanguage,
    required this.originalTitle,
    required this.geo,
    required this.fechaHora,
    required this.nickname,
  });

  final int id;
  final String originalLanguage;
  final String originalTitle;
  final String geo;
  final String fechaHora;
  final String nickname;

  GeoPoint get geoPoint => GeoPoint.fromCsv(geo);

  DateTime? get generatedAt => parseDateTime(fechaHora);

  Map<String, dynamic> toMap() => {
    'id': id,
    'original_language': originalLanguage,
    'original_title': originalTitle,
    'geo': geo,
    'fechaHora': fechaHora,
    'nickname': nickname,
  };

  String toJsonString() => jsonEncode(toMap());

  factory QrMoviePayload.fromRaw(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map) {
      throw const FormatException('El QR no contiene un objeto JSON válido.');
    }

    return QrMoviePayload.fromMap(Map<String, dynamic>.from(decoded));
  }

  factory QrMoviePayload.fromMap(Map<String, dynamic> json) {
    final rawId = json['id'];
    final int? parsedId = switch (rawId) {
      int value => value,
      num value => value.toInt(),
      String value => int.tryParse(value),
      _ => null,
    };

    if (parsedId == null) {
      throw const FormatException('El campo id del QR es inválido.');
    }

    final originalLanguage = (json['original_language'] ?? '')
        .toString()
        .trim();
    final originalTitle = (json['original_title'] ?? '').toString().trim();
    final geo = (json['geo'] ?? '').toString().trim();
    final fechaHora = (json['fechaHora'] ?? '').toString().trim();
    final nickname = (json['nickname'] ?? '').toString().trim();

    if (originalLanguage.isEmpty ||
        originalTitle.isEmpty ||
        geo.isEmpty ||
        fechaHora.isEmpty ||
        nickname.isEmpty) {
      throw const FormatException(
        'El QR no contiene todos los campos requeridos.',
      );
    }

    GeoPoint.fromCsv(geo);
    if (parseDateTime(fechaHora) == null) {
      throw const FormatException(
        'El campo fechaHora del QR debe tener formato yyyy-MM-dd HH:mm:ss.',
      );
    }

    return QrMoviePayload(
      id: parsedId,
      originalLanguage: originalLanguage,
      originalTitle: originalTitle,
      geo: geo,
      fechaHora: fechaHora,
      nickname: nickname,
    );
  }

  static String formatDateTime(DateTime value) {
    String twoDigits(int number) => number.toString().padLeft(2, '0');

    return '${value.year}-${twoDigits(value.month)}-${twoDigits(value.day)} '
        '${twoDigits(value.hour)}:${twoDigits(value.minute)}:${twoDigits(value.second)}';
  }

  static DateTime? parseDateTime(String rawValue) {
    final trimmed = rawValue.trim();
    if (trimmed.isEmpty) return null;

    final normalized = trimmed.replaceFirst(' ', 'T');
    return DateTime.tryParse(normalized);
  }
}
