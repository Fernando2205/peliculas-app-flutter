class GeoPoint {
  const GeoPoint({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  String toCsvString({int decimals = 6}) {
    return '${latitude.toStringAsFixed(decimals)},${longitude.toStringAsFixed(decimals)}';
  }

  Map<String, double> toMap() => {'lat': latitude, 'lng': longitude};

  static bool isValidLatitude(double value) {
    return value.isFinite && value >= -90 && value <= 90;
  }

  static bool isValidLongitude(double value) {
    return value.isFinite && value >= -180 && value <= 180;
  }

  factory GeoPoint.fromCsv(String value) {
    final chunks = value.split(',');
    if (chunks.length != 2) {
      throw const FormatException(
        'El campo geo debe tener formato latitud,longitud.',
      );
    }

    final lat = double.tryParse(chunks[0].trim());
    final lng = double.tryParse(chunks[1].trim());
    if (lat == null || lng == null) {
      throw const FormatException(
        'No se pudieron interpretar las coordenadas del QR.',
      );
    }

    if (!isValidLatitude(lat) || !isValidLongitude(lng)) {
      throw const FormatException(
        'Las coordenadas del QR son inválidas. Verifica latitud y longitud.',
      );
    }

    return GeoPoint(latitude: lat, longitude: lng);
  }
}
