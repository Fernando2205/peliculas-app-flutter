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
  static const Color _bgTop = Color(0xFF0B1324);
  static const Color _bgBottom = Color(0xFF04070E);
  static const Color _accentCyan = Color(0xFF22D3EE);
  static const Color _panelColor = Color(0xFF111A2D);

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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_errorFrom(error))));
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
            content: Text(
              'No se detectó un código QR en la imagen seleccionada.',
            ),
          ),
        );
        return;
      }

      await _processRawPayload(rawPayload);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_errorFrom(error))));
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
      backgroundColor: _bgBottom,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: const Text(
          'Leer QR de película',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Historial de lecturas',
            onPressed: () => Navigator.pushNamed(context, 'qrReadsHistory'),
            icon: const Icon(Icons.history_rounded),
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
              top: -80,
              right: -30,
              child: Container(
                width: 220,
                height: 220,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0x1622D3EE),
                ),
              ),
            ),
            Positioned(
              bottom: -90,
              left: -40,
              child: Container(
                width: 220,
                height: 220,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0x12F59E0B),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                      decoration: BoxDecoration(
                        color: _panelColor.withValues(alpha: 0.82),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.qr_code_scanner_rounded,
                                color: _accentCyan,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Escaneo entre dispositivos',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Enfoca el código con la cámara o carga una imagen desde galería.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: _accentCyan,
                                    foregroundColor: Colors.black,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                  ),
                                  onPressed: _isProcessingQr
                                      ? null
                                      : _scanFromGallery,
                                  icon: const Icon(
                                    Icons.photo_library_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Galería'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    side: const BorderSide(
                                      color: Colors.white24,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                  ),
                                  onPressed: () => Navigator.pushNamed(
                                    context,
                                    'qrReadsHistory',
                                  ),
                                  icon: const Icon(
                                    Icons.history_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Historial'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            MobileScanner(
                              controller: _controller,
                              onDetect: _onDetect,
                            ),
                            IgnorePointer(
                              child: Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Colors.white24,
                                    width: 1.2,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            ),
                            Align(
                              alignment: Alignment.center,
                              child: Container(
                                width: 245,
                                height: 245,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: _accentCyan.withValues(alpha: 0.85),
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: 16,
                              right: 16,
                              bottom: 16,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.72),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Colors.white12),
                                ),
                                child: Text(
                                  _isProcessingQr || _isAnalyzingImage
                                      ? 'Procesando lectura...'
                                      : 'Alinea el QR dentro del recuadro',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: _isProcessingQr || _isAnalyzingImage
                                        ? _accentCyan
                                        : Colors.white70,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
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
                                      CircularProgressIndicator(
                                        color: _accentCyan,
                                      ),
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
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
