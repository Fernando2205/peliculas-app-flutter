import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:flutter_application_peliculas202601/models/models.dart';
import 'package:flutter_application_peliculas202601/services/services.dart';

class QrReadMapScreen extends StatefulWidget {
  const QrReadMapScreen({super.key});

  @override
  State<QrReadMapScreen> createState() => _QrReadMapScreenState();
}

class _QrReadMapScreenState extends State<QrReadMapScreen> {
  static const Color _bgTop = Color(0xFF0B1324);
  static const Color _bgBottom = Color(0xFF04070E);
  static const Color _panelColor = Color(0xFF111A2D);
  static const Color _accentCyan = Color(0xFF22D3EE);
  static const Color _accentBlue = Color(0xFF38BDF8);

  QrReadRecord? _record;
  Future<RouteInfo>? _routeFuture;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is QrReadRecord) {
      _record = args;

      if (_isValidPoint(args.generatorLocation) &&
          _isValidPoint(args.readerLocation)) {
        _routeFuture = RouteService.getDrivingRoute(
          from: args.generatorLocation,
          to: args.readerLocation,
        );
      }
    }

    _initialized = true;
  }

  String _distanceLabel(double meters) {
    if (meters < 1000) return '${meters.toStringAsFixed(0)} m';
    return '${(meters / 1000).toStringAsFixed(2)} km';
  }

  String _durationLabel(double seconds) {
    if (seconds <= 0) return '0 min';

    final totalMinutes = (seconds / 60).round();
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;

    if (hours == 0) {
      return '$minutes min';
    }

    return '${hours}h ${minutes.toString().padLeft(2, '0')}min';
  }

  String _coordLabel(GeoPoint point) {
    return '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}';
  }

  bool _isValidPoint(GeoPoint point) {
    return GeoPoint.isValidLatitude(point.latitude) &&
        GeoPoint.isValidLongitude(point.longitude);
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
    if (!_initialized) {
      return const Scaffold(
        backgroundColor: _bgBottom,
        body: Center(child: CircularProgressIndicator(color: _accentCyan)),
      );
    }

    final record = _record;
    if (record == null) {
      return Scaffold(
        backgroundColor: _bgBottom,
        appBar: AppBar(
          backgroundColor: _bgBottom,
          title: const Text('Mapa de lectura'),
        ),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(18),
            child: Text(
              'No se recibió un registro de lectura válido.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final generated = record.generatorLocation;
    final reader = record.readerLocation;

    if (!_isValidPoint(generated) || !_isValidPoint(reader)) {
      return Scaffold(
        backgroundColor: _bgBottom,
        appBar: AppBar(
          backgroundColor: _bgBottom,
          title: const Text('Mapa de lectura'),
        ),
        body: Center(
          child: Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _panelColor.withValues(alpha: 0.86),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white12),
            ),
            child: const Text(
              'No se puede abrir el mapa porque el QR contiene coordenadas inválidas.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70),
            ),
          ),
        ),
      );
    }

    final generatedLatLng = LatLng(generated.latitude, generated.longitude);
    final readerLatLng = LatLng(reader.latitude, reader.longitude);
    final center = LatLng(
      (generated.latitude + reader.latitude) / 2,
      (generated.longitude + reader.longitude) / 2,
    );

    final directDistanceMeters = record.distanceInMeters;

    return FutureBuilder<RouteInfo>(
      future: _routeFuture,
      builder: (context, snapshot) {
        final route = snapshot.data;
        final hasRealRoute = route != null && route.points.length >= 2;

        final routeDistance = hasRealRoute ? route.distanceMeters : null;
        final routeDuration = hasRealRoute ? route.durationSeconds : null;

        final mapPoints = hasRealRoute
            ? route.points
                  .where(_isValidPoint)
                  .map((point) => LatLng(point.latitude, point.longitude))
                  .toList()
            : <LatLng>[generatedLatLng, readerLatLng];

        final hasDrawableRealRoute = hasRealRoute && mapPoints.length >= 2;

        final routeStatus = switch (snapshot.connectionState) {
          ConnectionState.waiting => 'Calculando ruta real por carretera...',
          _ when snapshot.hasError =>
            'No se pudo consultar la ruta real. Se muestra línea directa.',
          _ => null,
        };

        final distanceForZoom = routeDistance ?? directDistanceMeters;
        final zoomDistance = distanceForZoom.isFinite
            ? distanceForZoom
            : directDistanceMeters;

        return Scaffold(
          backgroundColor: _bgBottom,
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            elevation: 0,
            title: const Text(
              'Mapa de lectura QR',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            backgroundColor: Colors.transparent,
          ),
          body: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [_bgTop, _bgBottom],
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: -70,
                  right: -40,
                  child: Container(
                    width: 220,
                    height: 220,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0x1622D3EE),
                    ),
                  ),
                ),
                SafeArea(
                  child: Column(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Stack(
                              children: [
                                FlutterMap(
                                  options: MapOptions(
                                    initialCenter: center,
                                    initialZoom: _zoomByDistance(zoomDistance),
                                  ),
                                  children: [
                                    TileLayer(
                                      urlTemplate:
                                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                      userAgentPackageName:
                                          'com.example.flutter_application_peliculas202601',
                                    ),
                                    PolylineLayer(
                                      polylines: [
                                        Polyline(
                                          points: mapPoints,
                                          color: hasDrawableRealRoute
                                              ? _accentBlue
                                              : _accentCyan,
                                          strokeWidth: hasDrawableRealRoute
                                              ? 5
                                              : 4,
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
                                        TextSourceAttribution(
                                          'OpenStreetMap contributors',
                                        ),
                                        TextSourceAttribution(
                                          'Routing by OSRM',
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                if (routeStatus != null)
                                  Align(
                                    alignment: Alignment.topCenter,
                                    child: Container(
                                      margin: const EdgeInsets.all(12),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black87,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: Colors.white12,
                                        ),
                                      ),
                                      child: Text(
                                        routeStatus,
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                        decoration: BoxDecoration(
                          color: _panelColor.withValues(alpha: 0.86),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              record.payload.originalTitle,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Recomendada por: ${record.payload.nickname}',
                              style: const TextStyle(color: Colors.white70),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _InfoPill(
                                  label:
                                      'Distancia directa: ${_distanceLabel(directDistanceMeters)}',
                                  color: _accentCyan,
                                ),
                                if (routeDistance != null &&
                                    routeDistance.isFinite)
                                  _InfoPill(
                                    label:
                                        'Ruta real: ${_distanceLabel(routeDistance)}',
                                    color: _accentBlue,
                                  ),
                                if (routeDuration != null &&
                                    routeDuration.isFinite)
                                  _InfoPill(
                                    label:
                                        'Tiempo: ${_durationLabel(routeDuration)}',
                                    color: const Color(0xFF22C55E),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Generado: ${record.generatedAt}\n'
                              'Leído: ${record.readAt}\n'
                              'Geo generación: ${_coordLabel(generated)}\n'
                              'Geo lectura: ${_coordLabel(reader)}',
                              style: const TextStyle(
                                color: Colors.white70,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.17),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.38)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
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
