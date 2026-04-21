import 'package:flutter/material.dart';

import 'package:flutter_application_peliculas202601/models/models.dart';
import 'package:flutter_application_peliculas202601/services/services.dart';

class QrReadsHistoryScreen extends StatefulWidget {
  const QrReadsHistoryScreen({super.key});

  @override
  State<QrReadsHistoryScreen> createState() => _QrReadsHistoryScreenState();
}

class _QrReadsHistoryScreenState extends State<QrReadsHistoryScreen> {
  static const Color _bgTop = Color(0xFF0B1324);
  static const Color _bgBottom = Color(0xFF04070E);
  static const Color _panelColor = Color(0xFF111A2D);
  static const Color _accentCyan = Color(0xFF22D3EE);

  final QrHistoryService _historyService = QrHistoryService();

  bool _isLoading = true;
  List<QrReadRecord> _records = const <QrReadRecord>[];

  @override
  void initState() {
    super.initState();
    _loadReads();
  }

  Future<void> _loadReads() async {
    setState(() => _isLoading = true);
    final records = await _historyService.getAllReads();
    if (!mounted) return;

    setState(() {
      _records = records;
      _isLoading = false;
    });
  }

  String _distanceLabel(double meters) {
    if (meters < 1000) {
      return '${meters.toStringAsFixed(0)} m';
    }
    return '${(meters / 1000).toStringAsFixed(2)} km';
  }

  String _totalDistanceLabel() {
    if (_records.isEmpty) return '0 km';

    final totalMeters = _records.fold<double>(
      0,
      (current, record) => current + record.distanceInMeters,
    );

    return '${(totalMeters / 1000).toStringAsFixed(2)} km';
  }

  Future<void> _clearHistory() async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Borrar historial'),
          content: const Text(
            'Se eliminarán todas las lecturas de QR guardadas en este celular.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Borrar'),
            ),
          ],
        );
      },
    );

    if (shouldClear != true) return;

    await _historyService.clearAllReads();
    await _loadReads();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Historial de lecturas eliminado.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgBottom,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: const Text(
          'Historial de lecturas QR',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Escanear nuevo QR',
            onPressed: () => Navigator.pushNamed(context, 'qrScanner'),
            icon: const Icon(Icons.qr_code_scanner_rounded),
          ),
          IconButton(
            tooltip: 'Borrar historial',
            onPressed: _records.isEmpty ? null : _clearHistory,
            icon: const Icon(Icons.delete_sweep_rounded),
          ),
        ],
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
            SafeArea(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: _accentCyan));
    }

    if (_records.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _panelColor.withValues(alpha: 0.82),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white10),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.history_toggle_off,
                  size: 52,
                  color: Colors.white54,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Aún no hay lecturas de QR en este dispositivo.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: _accentCyan,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: () => Navigator.pushNamed(context, 'qrScanner'),
                  icon: const Icon(Icons.qr_code_scanner_rounded),
                  label: const Text('Leer mi primer QR'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadReads,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
        itemCount: _records.length + 1,
        separatorBuilder: (_, index) => index == 0
            ? const SizedBox(height: 12)
            : const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
              decoration: BoxDecoration(
                color: _panelColor.withValues(alpha: 0.82),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white10),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _accentCyan.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.qr_code_2_rounded,
                      color: _accentCyan,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_records.length} lecturas registradas',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Distancia total directa: ${_totalDistanceLabel()}',
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          final record = _records[index - 1];
          return InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () =>
                Navigator.pushNamed(context, 'qrReadMap', arguments: record),
            child: Ink(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white10),
              ),
              padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          record.payload.originalTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          'Recomendó: ${record.payload.nickname}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Generado: ${record.generatedAt}',
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 11.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Leído: ${record.readAt}',
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.map_rounded,
                        color: _accentCyan,
                        size: 21,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _distanceLabel(record.distanceInMeters),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
