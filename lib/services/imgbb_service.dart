import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ImgbbService {
  // Api key de ImgBB
  static String get _imgbbToken => dotenv.env['IMGBB_API_KEY'] ?? '';

  /// Sube la imagen seleccionada y retorna la URL directa de la imagen
  static Future<String?> uploadImage(XFile imageFile) async {
    if (_imgbbToken.isEmpty) {
      debugPrint('No se encontro la API KEY de imgBB');
      return null;
    }

    try {
      final url = Uri.parse('https://api.imgbb.com/1/upload');
      final request = http.MultipartRequest('POST', url);

      // ImgBB require la key como parámetro de la URL o en el body
      request.fields['key'] = _imgbbToken;

      final file = await http.MultipartFile.fromPath('image', imageFile.path);
      request.files.add(file);

      final response = await request.send();

      if (response.statusCode == 200) {
        final respString = await response.stream.bytesToString();
        final Map<String, dynamic> respMap = json.decode(respString);

        if (respMap['success'] == true) {
          return respMap['data']['url'];
        }
      }
      return null;
    } catch (e) {
      debugPrint('Error al subir imagen a ImgBB: $e');
      return null;
    }
  }
}
