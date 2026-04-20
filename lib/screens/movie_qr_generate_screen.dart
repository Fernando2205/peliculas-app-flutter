import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:flutter_application_peliculas202601/models/models.dart';
import 'package:flutter_application_peliculas202601/services/services.dart';

class MovieQrGenerateScreen extends StatefulWidget {
  const MovieQrGenerateScreen({super.key});

  @override
  State<MovieQrGenerateScreen> createState() => _MovieQrGenerateScreenState();
}

class _MovieQrGenerateScreenState extends State<MovieQrGenerateScreen> {
  Movie? _movie;
  QrMoviePayload? _payload;
  bool _initialized = false;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Movie) {
      _movie = args;
      _createPayload();
    } else {
      _errorMessage = 'No se recibió una película válida para generar el QR.';
    }

    _initialized = true;
  }

  Future<void> _createPayload() async {
    final movie = _movie;
    if (movie == null) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final nickname = await context.read<AuthService>().readNickname();
      final location = await LocationService.getCurrentLocation();

      final payload = QrMoviePayload(
        id: movie.id,
        originalLanguage: movie.originalLanguage,
        originalTitle: movie.originalTitle,
        geo: location.toCsvString(),
        fechaHora: QrMoviePayload.formatDateTime(DateTime.now()),
        nickname: nickname,
      );

      if (!mounted) return;
      setState(() {
        _payload = payload;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = _errorFrom(error);
      });
    }
  }

  String _errorFrom(Object error) {
    if (error is LocationServiceException) return error.message;
    if (error is FormatException) return error.message;
    return 'No fue posible generar el QR en este momento.';
  }

  Future<void> _copyJsonPayload() async {
    final payload = _payload;
    if (payload == null) return;

    await Clipboard.setData(ClipboardData(text: payload.toJsonString()));
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('JSON del QR copiado al portapapeles.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final movie = _movie;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      appBar: AppBar(
        title: const Text('QR de recomendación'),
        backgroundColor: const Color(0xFF0A0A0F),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
        child: _buildBody(movie),
      ),
    );
  }

  Widget _buildBody(Movie? movie) {
    if (!_initialized || _isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Color(0xFF22D3EE)),
            SizedBox(height: 12),
            Text(
              'Preparando el QR de recomendación...',
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
      );
    }

    if (movie == null) {
      return _ErrorState(
        message: _errorMessage ?? 'No se encontró la información de la película.',
      );
    }

    if (_errorMessage != null) {
      return _ErrorState(
        message: _errorMessage!,
        onRetry: _createPayload,
      );
    }

    final payload = _payload;
    if (payload == null) {
      return _ErrorState(
        message: 'No se pudo construir la información del QR.',
        onRetry: _createPayload,
      );
    }

    final payloadJson = payload.toJsonString();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            movie.originalTitle,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'ID: ${movie.id} • Idioma: ${movie.originalLanguage.toUpperCase()}',
            style: const TextStyle(color: Colors.white54, fontSize: 13),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: QrImageView(
                data: payloadJson,
                version: QrVersions.auto,
                size: 260,
                backgroundColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Este QR ya incluye película, ubicación de recomendación, fecha/hora y nickname.',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 16),
          _InfoChip(label: 'Nickname', value: payload.nickname),
          const SizedBox(height: 8),
          _InfoChip(label: 'Geo generación', value: payload.geo),
          const SizedBox(height: 8),
          _InfoChip(label: 'Fecha generación', value: payload.fechaHora),
          const SizedBox(height: 18),
          const Text(
            'JSON del QR',
            style: TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.32),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white12),
            ),
            child: SelectableText(
              payloadJson,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _copyJsonPayload,
                  icon: const Icon(Icons.copy_all_rounded),
                  label: const Text('Copiar JSON'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => Navigator.pushNamed(context, 'qrScanner'),
                  icon: const Icon(Icons.qr_code_scanner_rounded),
                  label: const Text('Ir a lector'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white10),
      ),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.white60, fontSize: 13),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, color: Colors.white54, size: 42),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reintentar'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}