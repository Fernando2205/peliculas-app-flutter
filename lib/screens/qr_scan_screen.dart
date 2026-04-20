import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:flutter_application_peliculas202601/models/models.dart';
import 'package:flutter_application_peliculas202601/services/services.dart';

class QrScanScreen extends StatefulWidget {
  const QrScanScreen({super.key});

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.qrCode],
  );
  final QrHistoryService _historyService = QrHistoryService();

  bool _isProcessingQr = false;
  bool _isAnalyzingImage = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? _firstRawValue(BarcodeCapture? capture) {
    if (capture == null) return null;

    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue?.trim();
      if (raw != null && raw.isNotEmpty) return raw;
    }

    return null;
  }

  String _errorFrom(Object error) {
    if (error is LocationServiceException) return error.message;
    if (error is FormatException) {
      return 'QR inválido: ${error.message}';
    }

    return 'No fue posible procesar el código QR.';
  }

  Future<void> _processRawPayload(String rawPayload) async {
    if (_isProcessingQr) return;

    setState(() => _isProcessingQr = true);
    await _controller.stop();

    try {
      final payload = QrMoviePayload.fromRaw(rawPayload);
      final readerLocation = await LocationService.getCurrentLocation();
      final record = QrReadRecord.fromScan(
        payload: payload,
        readerLocation: readerLocation,
        scannedAt: DateTime.now(),
        rawPayload: rawPayload,
      );

      await _historyService.addRead(record);

      if (!mounted) return;
      await Navigator.pushNamed(context, 'qrReadMap', arguments: record);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_errorFrom(error))),
      );
    } finally {
      if (mounted) {
        setState(() => _isProcessingQr = false);
      }
      await _controller.start();
    }
  }

  Future<void> _scanFromGallery() async {
    if (_isAnalyzingImage || _isProcessingQr) return;

    setState(() => _isAnalyzingImage = true);
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(source: ImageSource.gallery);
      if (image == null) return;

      final capture = await _controller.analyzeImage(image.path);
      final rawPayload = _firstRawValue(capture);

      if (rawPayload == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se detectó un código QR en la imagen seleccionada.'),
          ),
        );
        return;
      }

      await _processRawPayload(rawPayload);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_errorFrom(error))),
      );
    } finally {
      if (mounted) {
        setState(() => _isAnalyzingImage = false);
      }
    }
  }

  void _onDetect(BarcodeCapture capture) {
    if (_isProcessingQr || _isAnalyzingImage) return;

    final rawPayload = _firstRawValue(capture);
    if (rawPayload == null) return;

    _processRawPayload(rawPayload);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      appBar: AppBar(
        title: const Text('Leer QR de película'),
        backgroundColor: const Color(0xFF0A0A0F),
        actions: [
          IconButton(
            tooltip: 'Historial de lecturas',
            onPressed: () => Navigator.pushNamed(context, 'qrReadsHistory'),
            icon: const Icon(Icons.history_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Escanea desde cámara o una imagen',
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: _isProcessingQr ? null : _scanFromGallery,
                    icon: const Icon(Icons.photo_library_rounded),
                    label: const Text('Leer QR desde imagen en galería'),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                MobileScanner(controller: _controller, onDetect: _onDetect),
                IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white24, width: 1.2),
                    ),
                  ),
                ),
                if (_isProcessingQr || _isAnalyzingImage)
                  Container(
                    color: Colors.black54,
                    child: const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(color: Color(0xFF22D3EE)),
                          SizedBox(height: 12),
                          Text(
                            'Procesando QR...',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}