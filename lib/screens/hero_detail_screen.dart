import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:flutter_application_peliculas202601/models/models.dart';
import 'package:flutter_application_peliculas202601/providers/heroes_provider.dart';
import 'package:flutter_application_peliculas202601/widgets/hero_form_dialog.dart';

class HeroDetailScreen extends StatefulWidget {
  const HeroDetailScreen({super.key});

  @override
  State<HeroDetailScreen> createState() => _HeroDetailScreenState();
}

class _HeroDetailScreenState extends State<HeroDetailScreen> {
  HeroeApi? _hero;
  bool _initialized = false;
  bool _isUpdating = false;
  bool _isDeleting = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is HeroeApi) {
      _hero = args;
    }

    _initialized = true;
  }

  void _showFeedback(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  String _formatDateLabel(String rawDate) {
    final parsed = DateTime.tryParse(rawDate);
    if (parsed == null) return 'No definida';
    return '${parsed.year.toString().padLeft(4, '0')}-${parsed.month.toString().padLeft(2, '0')}-${parsed.day.toString().padLeft(2, '0')}';
  }

  bool _isNetworkImage(String url) {
    return url.startsWith('http://') || url.startsWith('https://');
  }

  Future<HeroeApi?> _showEditDialog(HeroeApi currentHero) {
    return showHeroFormDialog(
      context,
      currentHero: currentHero,
      title: 'Editar Heroe',
      saveButtonText: 'Guardar cambios',
      imageButtonText: 'Cambiar imagen',
      onFeedback: _showFeedback,
    );
  }

  Future<void> _editHero() async {
    if (_hero == null) return;

    final edited = await _showEditDialog(_hero!);
    if (edited == null) return;
    if (!mounted) return;

    setState(() => _isUpdating = true);
    final provider = context.read<HeroesProvider>();
    final error = await provider.updateHero(edited);

    if (!mounted) return;
    setState(() => _isUpdating = false);

    if (error == null) {
      setState(() => _hero = edited);
      _showFeedback('Heroe actualizado');
    } else {
      _showFeedback(error);
    }
  }

  Future<void> _deleteHero() async {
    if (_hero == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF0F1722),
          title: const Text(
            'Eliminar heroe',
            style: TextStyle(color: Colors.white),
          ),
          content: Text(
            '¿Eliminar a ${_hero!.nombre}?',
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;
    if (!mounted) return;

    setState(() => _isDeleting = true);
    final provider = context.read<HeroesProvider>();
    final error = await provider.deleteHero(_hero!.id);

    if (!mounted) return;
    setState(() => _isDeleting = false);

    if (error == null) {
      _showFeedback('Heroe eliminado');
      Navigator.pop(context, true);
    } else {
      _showFeedback(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hero = _hero;
    if (hero == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF02111B),
        body: Center(
          child: Text(
            'No se encontro el heroe',
            style: TextStyle(color: Colors.white70),
          ),
        ),
      );
    }

    final isBusy = _isUpdating || _isDeleting;
    final hasNetworkImage = _isNetworkImage(hero.img);

    return Scaffold(
      backgroundColor: const Color(0xFF02111B),
      appBar: AppBar(
        title: const Text('Detalle Heroe'),
        backgroundColor: const Color(0xFF02111B),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  color: Colors.white10,
                  shape: BoxShape.circle,
                  image: hasNetworkImage
                      ? DecorationImage(
                          image: NetworkImage(hero.img),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: !hasNetworkImage
                    ? const Icon(
                        Icons.image_rounded,
                        color: Colors.white54,
                        size: 44,
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              hero.nombre,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white10,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    hero.casa.isEmpty ? 'Casa no definida' : hero.casa,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white10,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Aparicion: ${_formatDateLabel(hero.aparicion)}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Text(
              'Biografia',
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hero.bio.isEmpty ? 'Sin biografia disponible.' : hero.bio,
              style: const TextStyle(color: Colors.white70, height: 1.4),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isBusy ? null : _editHero,
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.edit_rounded),
                    label: Text(_isUpdating ? 'Actualizando...' : 'Editar'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isBusy ? null : _deleteHero,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: Text(_isDeleting ? 'Eliminando...' : 'Eliminar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
