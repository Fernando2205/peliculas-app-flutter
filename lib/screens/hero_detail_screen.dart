import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import 'package:flutter_application_peliculas202601/models/models.dart';
import 'package:flutter_application_peliculas202601/providers/heroes_provider.dart';
import 'package:flutter_application_peliculas202601/services/imgbb_service.dart';

class HeroDetailScreen extends StatefulWidget {
  const HeroDetailScreen({super.key});

  @override
  State<HeroDetailScreen> createState() => _HeroDetailScreenState();
}

class _HeroDetailScreenState extends State<HeroDetailScreen> {
  final _picker = ImagePicker();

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
    return showDialog<HeroeApi>(
      context: context,
      builder: (dialogContext) {
        return _EditHeroDialog(
          currentHero: currentHero,
          picker: _picker,
          onFeedback: _showFeedback,
        );
      },
    );
  }

  Future<void> _editHero() async {
    if (_hero == null) return;

    final edited = await _showEditDialog(_hero!);
    if (edited == null) return;

    setState(() => _isUpdating = true);
    final provider = Provider.of<HeroesProvider>(context, listen: false);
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

    setState(() => _isDeleting = true);
    final provider = Provider.of<HeroesProvider>(context, listen: false);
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

class _EditHeroDialog extends StatefulWidget {
  const _EditHeroDialog({
    required this.currentHero,
    required this.picker,
    required this.onFeedback,
  });

  final HeroeApi currentHero;
  final ImagePicker picker;
  final ValueChanged<String> onFeedback;

  @override
  State<_EditHeroDialog> createState() => _EditHeroDialogState();
}

class _EditHeroDialogState extends State<_EditHeroDialog> {
  late final TextEditingController _nombreCtrl;
  late final TextEditingController _bioCtrl;
  late final TextEditingController _imgCtrl;
  late final TextEditingController _aparicionCtrl;
  late final TextEditingController _casaCtrl;

  bool _isUploadingImage = false;

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController(text: widget.currentHero.nombre);
    _bioCtrl = TextEditingController(text: widget.currentHero.bio);
    _imgCtrl = TextEditingController(text: widget.currentHero.img);
    _aparicionCtrl = TextEditingController(text: widget.currentHero.aparicion);
    _casaCtrl = TextEditingController(text: widget.currentHero.casa);
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _bioCtrl.dispose();
    _imgCtrl.dispose();
    _aparicionCtrl.dispose();
    _casaCtrl.dispose();
    super.dispose();
  }

  bool _isNetworkImage(String url) {
    return url.startsWith('http://') || url.startsWith('https://');
  }

  Future<void> _pickAparicionDate() async {
    final initialDate =
        DateTime.tryParse(_aparicionCtrl.text) ?? DateTime(2000, 1, 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );

    if (picked == null || !mounted) return;

    _aparicionCtrl.text =
        '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    setState(() {});
  }

  Future<ImageSource?> _selectImageSource() {
    return showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: const Color(0xFF0F1722),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(
                  Icons.photo_camera_outlined,
                  color: Colors.white70,
                ),
                title: const Text(
                  'Tomar foto',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: Colors.white70,
                ),
                title: const Text(
                  'Elegir de galeria',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickAndUploadImage() async {
    final source = await _selectImageSource();
    if (source == null) return;

    final photo = await widget.picker.pickImage(
      source: source,
      imageQuality: 80,
    );
    if (photo == null || !mounted) return;

    setState(() => _isUploadingImage = true);
    final uploadedUrl = await ImgbbService.uploadImage(photo);
    if (!mounted) return;
    setState(() => _isUploadingImage = false);

    if (uploadedUrl != null && uploadedUrl.isNotEmpty) {
      _imgCtrl.text = uploadedUrl;
      setState(() {});
      widget.onFeedback('Imagen subida correctamente');
    } else {
      widget.onFeedback('No se pudo subir la imagen');
    }
  }

  void _save() {
    if (_isUploadingImage) return;
    if (_nombreCtrl.text.trim().isEmpty) return;

    Navigator.pop(
      context,
      widget.currentHero.copyWith(
        nombre: _nombreCtrl.text.trim(),
        bio: _bioCtrl.text.trim(),
        img: _imgCtrl.text.trim(),
        aparicion: _aparicionCtrl.text.trim(),
        casa: _casaCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasNetworkImage = _isNetworkImage(_imgCtrl.text);

    return PopScope(
      canPop: !_isUploadingImage,
      child: AlertDialog(
        backgroundColor: const Color(0xFF0F1722),
        title: const Text(
          'Editar Heroe',
          style: TextStyle(color: Colors.white),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nombreCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  labelStyle: TextStyle(color: Colors.white60),
                ),
              ),
              TextField(
                controller: _casaCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Casa',
                  labelStyle: TextStyle(color: Colors.white60),
                ),
              ),
              TextField(
                controller: _aparicionCtrl,
                readOnly: true,
                onTap: _pickAparicionDate,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Aparicion (YYYY-MM-DD)',
                  labelStyle: const TextStyle(color: Colors.white60),
                  suffixIcon: IconButton(
                    onPressed: _pickAparicionDate,
                    icon: const Icon(Icons.calendar_today_rounded, size: 18),
                  ),
                ),
              ),
              TextField(
                controller: _bioCtrl,
                maxLines: 3,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Bio',
                  labelStyle: TextStyle(color: Colors.white60),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      shape: BoxShape.circle,
                      image: hasNetworkImage
                          ? DecorationImage(
                              image: NetworkImage(_imgCtrl.text),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: _isUploadingImage
                        ? const Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFFA78BFA),
                              ),
                            ),
                          )
                        : (!hasNetworkImage
                              ? const Icon(
                                  Icons.image_rounded,
                                  color: Colors.white54,
                                )
                              : null),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isUploadingImage ? null : _pickAndUploadImage,
                      icon: const Icon(Icons.upload_rounded),
                      label: const Text('Cambiar imagen'),
                    ),
                  ),
                ],
              ),
              if (_isUploadingImage)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFFA78BFA),
                        ),
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Subiendo imagen...',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              TextField(
                controller: _imgCtrl,
                readOnly: true,
                style: const TextStyle(color: Colors.white70),
                decoration: const InputDecoration(
                  labelText: 'URL Imagen (solo lectura)',
                  labelStyle: TextStyle(color: Colors.white60),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _isUploadingImage ? null : () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: _save,
            child: const Text('Guardar cambios'),
          ),
        ],
      ),
    );
  }
}
