class GeoPoint {
  const GeoPoint({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  String toCsvString({int decimals = 6}) {
    return '${latitude.toStringAsFixed(decimals)},${longitude.toStringAsFixed(decimals)}';
  }

  Map<String, double> toMap() => {'lat': latitude, 'lng': longitude};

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

    return GeoPoint(latitude: lat, longitude: lng);
  }
}
