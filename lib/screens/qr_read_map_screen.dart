import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:flutter_application_peliculas202601/models/models.dart';

class QrReadMapScreen extends StatelessWidget {
  const QrReadMapScreen({super.key});

  String _distanceLabel(double meters) {
    if (meters < 1000) return '${meters.toStringAsFixed(0)} m';
    return '${(meters / 1000).toStringAsFixed(2)} km';
  }

  String _coordLabel(GeoPoint point) {
    return '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}';
  }

  double _zoomByDistance(double meters) {
    if (meters <= 120) return 17;
    if (meters <= 400) return 16;
    if (meters <= 900) return 15;
    if (meters <= 1800) return 14;
    if (meters <= 5000) return 13;
    if (meters <= 12000) return 12;
    return 11;
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is! QrReadRecord) {
      return Scaffold(
        appBar: AppBar(title: const Text('Mapa de lectura')),
        body: const Center(
          child: Text('No se recibió un registro de lectura válido.'),
        ),
      );
    }

    final generated = args.generatorLocation;
    final reader = args.readerLocation;

    final generatedLatLng = LatLng(generated.latitude, generated.longitude);
    final readerLatLng = LatLng(reader.latitude, reader.longitude);
    final center = LatLng(
      (generated.latitude + reader.latitude) / 2,
      (generated.longitude + reader.longitude) / 2,
    );

    final distanceMeters = args.distanceInMeters;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      appBar: AppBar(
        title: const Text('Mapa de lectura QR'),
        backgroundColor: const Color(0xFF0A0A0F),
      ),
      body: Column(
        children: [
          Expanded(
            child: FlutterMap(
              options: MapOptions(
                initialCenter: center,
                initialZoom: _zoomByDistance(distanceMeters),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName:
                      'com.example.flutter_application_peliculas202601',
                ),
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: [generatedLatLng, readerLatLng],
                      color: const Color(0xFF22D3EE),
                      strokeWidth: 4,
                    ),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: generatedLatLng,
                      width: 95,
                      height: 76,
                      child: const _MapMarker(
                        icon: Icons.flag_circle_rounded,
                        label: 'Generación',
                        color: Color(0xFF22C55E),
                      ),
                    ),
                    Marker(
                      point: readerLatLng,
                      width: 95,
                      height: 76,
                      child: const _MapMarker(
                        icon: Icons.my_location_rounded,
                        label: 'Lectura',
                        color: Color(0xFFF97316),
                      ),
                    ),
                  ],
                ),
                RichAttributionWidget(
                  attributions: [
                    TextSourceAttribution('OpenStreetMap contributors'),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
            decoration: const BoxDecoration(
              color: Color(0xFF090910),
              border: Border(top: BorderSide(color: Colors.white10)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  args.payload.originalTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Recomendada por: ${args.payload.nickname}',
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 8),
                Text(
                  'Distancia entre generación y lectura: ${_distanceLabel(distanceMeters)}',
                  style: const TextStyle(
                    color: Color(0xFF22D3EE),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Generado: ${args.generatedAt}\n'
                  'Leído: ${args.readAt}\n'
                  'Geo generación: ${_coordLabel(generated)}\n'
                  'Geo lectura: ${_coordLabel(reader)}',
                  style: const TextStyle(color: Colors.white70, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MapMarker extends StatelessWidget {
  const _MapMarker({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 34),
        const SizedBox(height: 2),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.black87,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 10),
          ),
        ),
      ],
    );
  }
}
