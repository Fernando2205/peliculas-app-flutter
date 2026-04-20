import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

Future<ImageSource?> showImageSourcePicker(
  BuildContext context, {
  Color backgroundColor = const Color(0xFF0F1722),
}) {
  return showModalBottomSheet<ImageSource>(
    context: context,
    backgroundColor: backgroundColor,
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

Future<XFile?> pickImageFromSelectedSource(
  BuildContext context, {
  ImagePicker? picker,
  int imageQuality = 80,
  Color backgroundColor = const Color(0xFF0F1722),
}) async {
  final source = await showImageSourcePicker(
    context,
    backgroundColor: backgroundColor,
  );
  if (source == null) return null;

  final imagePicker = picker ?? ImagePicker();
  return imagePicker.pickImage(source: source, imageQuality: imageQuality);
}
