//import 'dart:convert';

import 'package:flutter/material.dart';
//import 'package:http/http.dart' as http;

class UsuarioFormProvider extends ChangeNotifier {
  // ignore: unnecessary_new
  GlobalKey<FormState> formKey = new GlobalKey<FormState>();

  String correo = '';
  String password = '';
  String nombre = '';
  String img = '';
  String rol = 'USER_ROLE';

  void updateImage(String newImg) {
    img = newImg;
    notifyListeners();
  }

  bool _isImageUploading = false;
  bool get isImageUploading => _isImageUploading;

  set isImageUploading(bool value) {
    _isImageUploading = value;
    notifyListeners();
  }

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  set isLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  bool isValidForm() {
    print(
      'Enviando datos al API: Correo: $correo - Clave: $password - Nombre: $nombre - Img: $img - Rol: $rol',
    );
    return formKey.currentState?.validate() ?? false;
  }
}
