import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class AuthService extends ChangeNotifier {
  final String _baseUrlLocal = 'api-heroes.up.railway.app';
  final storage = FlutterSecureStorage();

  Future<String?> createUser(
    String correo,
    String password,
    String nombre,
    String img,
    String rol,
  ) async {
    final Map<String, dynamic> authData = {
      'correo': correo,
      'password': password,
      'nombre': nombre,
      'img': img,
      'rol': rol,
    };

    final url = Uri.https(_baseUrlLocal, '/api/usuarios/register');

    final res = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode(authData),
    );

    final Map<String, dynamic> decodedRes = json.decode(res.body);
    final ok = decodedRes['ok'] ?? false;

    if (!ok) {
      final String mensaje = decodedRes['msg'] ?? 'Error desconocido';
      return 'Error en la autenticación: $mensaje';
    }

    return null;
  }

  Future<String?> login(String correo, String password) async {
    final Map<String, dynamic> authData = {
      'correo': correo,
      'password': password,
    };

    final url = Uri.https(_baseUrlLocal, '/api/usuarios/login');

    final res = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode(authData),
    );

    final Map<String, dynamic> decodedRes = json.decode(res.body);
    final ok = decodedRes['ok'] ?? false;

    if (!ok) {
      final String mensaje = decodedRes['msg'] ?? 'Error desconocido';
      return 'Error en la autenticación: $mensaje';
    }

    if (decodedRes.containsKey('token')) {
      await storage.write(key: 'token', value: decodedRes['token']);

      // Tratamos de guardar la foto de perfil en storage si viene en la respuesta del backend
      if (decodedRes.containsKey('usuario')) {
        String imgUrl = decodedRes['usuario']['img'] ?? '';
        await storage.write(key: 'img', value: imgUrl);
      }

      return null;
    }

    return null;
  }

  Future logout() async {
    await storage.delete(key: 'token');
    await storage.delete(key: 'img');
    return;
  }

  Future<String> readImage() async {
    return await storage.read(key: 'img') ?? '';
  }

  Future<bool> isLoggedIn() async {
    final token = await storage.read(key: 'token');
    return token != null && token.isNotEmpty;
  }
}
