import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:flutter_application_peliculas202601/helpers/image_source_picker.dart';
import 'package:flutter_application_peliculas202601/models/models.dart';
import 'package:flutter_application_peliculas202601/services/imgbb_service.dart';

Future<HeroeApi?> showHeroFormDialog(
  BuildContext context, {
  HeroeApi? currentHero,
  ImagePicker? picker,
  String? title,
  String saveButtonText = 'Guardar',
  String imageButtonText = 'Cargar imagen',
  ValueChanged<String>? onFeedback,
}) {
  return showDialog<HeroeApi>(
    context: context,
    builder: (_) {
      return HeroFormDialog(
        currentHero: currentHero,
        picker: picker,
        title: title,
        saveButtonText: saveButtonText,
        imageButtonText: imageButtonText,
        onFeedback: onFeedback,
      );
    },
  );
}

class HeroFormDialog extends StatefulWidget {
  const HeroFormDialog({
    super.key,
    this.currentHero,
    this.picker,
    this.title,
    required this.saveButtonText,
    required this.imageButtonText,
    this.onFeedback,
  });

  final HeroeApi? currentHero;
  final ImagePicker? picker;
  final String? title;
  final String saveButtonText;
  final String imageButtonText;
  final ValueChanged<String>? onFeedback;

  @override
  State<HeroFormDialog> createState() => _HeroFormDialogState();
}

class _HeroFormDialogState extends State<HeroFormDialog> {
  late final TextEditingController _nombreCtrl;
  late final TextEditingController _bioCtrl;
  late final TextEditingController _imgCtrl;
  late final TextEditingController _aparicionCtrl;
  late final TextEditingController _casaCtrl;
  late final ImagePicker _picker;

  bool _isUploadingImage = false;

  @override
  void initState() {
    super.initState();
    final currentHero = widget.currentHero;
    _nombreCtrl = TextEditingController(text: currentHero?.nombre ?? '');
    _bioCtrl = TextEditingController(text: currentHero?.bio ?? '');
    _imgCtrl = TextEditingController(text: currentHero?.img ?? '');
    _aparicionCtrl = TextEditingController(text: currentHero?.aparicion ?? '');
    _casaCtrl = TextEditingController(text: currentHero?.casa ?? '');
    _picker = widget.picker ?? ImagePicker();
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

  void _showFeedback(String message) {
    final callback = widget.onFeedback;
    if (callback != null) {
      callback(message);
      return;
    }

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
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

  Future<void> _pickAndUploadImage() async {
    final photo = await pickImageFromSelectedSource(
      context,
      picker: _picker,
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
      _showFeedback('Imagen subida correctamente');
    } else {
      _showFeedback('No se pudo subir la imagen');
    }
  }

  void _save() {
    if (_isUploadingImage) return;
    if (_nombreCtrl.text.trim().isEmpty) return;

    final currentHero = widget.currentHero;
    final result = currentHero == null
        ? HeroeApi(
            id: '',
            nombre: _nombreCtrl.text.trim(),
            bio: _bioCtrl.text.trim(),
            img: _imgCtrl.text.trim(),
            aparicion: _aparicionCtrl.text.trim(),
            casa: _casaCtrl.text.trim(),
          )
        : currentHero.copyWith(
            nombre: _nombreCtrl.text.trim(),
            bio: _bioCtrl.text.trim(),
            img: _imgCtrl.text.trim(),
            aparicion: _aparicionCtrl.text.trim(),
            casa: _casaCtrl.text.trim(),
          );

    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final hasNetworkImage = _isNetworkImage(_imgCtrl.text);
    final dialogTitle =
        widget.title ??
        (widget.currentHero == null ? 'Crear Heroe' : 'Editar Heroe');

    return PopScope(
      canPop: !_isUploadingImage,
      child: AlertDialog(
        backgroundColor: const Color(0xFF0F1722),
        title: Text(dialogTitle, style: const TextStyle(color: Colors.white)),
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
                      label: Text(widget.imageButtonText),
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
          ElevatedButton(onPressed: _save, child: Text(widget.saveButtonText)),
        ],
      ),
    );
  }
}
