import 'package:flutter/material.dart';

import 'package:flutter_application_peliculas202601/models/models.dart';
import 'package:flutter_application_peliculas202601/services/services.dart';

class QrReadsHistoryScreen extends StatefulWidget {
  const QrReadsHistoryScreen({super.key});

  @override
  State<QrReadsHistoryScreen> createState() => _QrReadsHistoryScreenState();
}

class _QrReadsHistoryScreenState extends State<QrReadsHistoryScreen> {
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
      backgroundColor: const Color(0xFF0A0A0F),
      appBar: AppBar(
        title: const Text('Historial de lecturas QR'),
        backgroundColor: const Color(0xFF0A0A0F),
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
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF22D3EE)),
      );
    }

    if (_records.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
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
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => Navigator.pushNamed(context, 'qrScanner'),
                icon: const Icon(Icons.qr_code_scanner_rounded),
                label: const Text('Leer mi primer QR'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadReads,
      child: ListView.separated(
        padding: const EdgeInsets.all(14),
        itemCount: _records.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final record = _records[index];
          return Card(
            color: Colors.white.withValues(alpha: 0.06),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: Colors.white10),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
              title: Text(
                record.payload.originalTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Recomendó: ${record.payload.nickname}\n'
                  'Generado: ${record.generatedAt}\n'
                  'Leído: ${record.readAt}',
                  style: const TextStyle(color: Colors.white70, height: 1.35),
                ),
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.map_rounded,
                    color: Colors.white70,
                    size: 20,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _distanceLabel(record.distanceInMeters),
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
              isThreeLine: true,
              onTap: () =>
                  Navigator.pushNamed(context, 'qrReadMap', arguments: record),
            ),
          );
        },
      ),
    );
  }
}
