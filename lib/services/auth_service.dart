import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class AuthService extends ChangeNotifier {
  final String _baseUrlLocal = 'api-heroes.up.railway.app';
  final storage = FlutterSecureStorage();

  String _fallbackNicknameFromEmail(String correo) {
    final trimmed = correo.trim();
    if (trimmed.isEmpty) return 'anonimo';

    final split = trimmed.split('@');
    final localPart = split.isNotEmpty ? split.first.trim() : trimmed;
    if (localPart.isEmpty) return 'anonimo';

    return localPart;
  }

  String _nicknameFromUser(dynamic rawUser, String correo) {
    if (rawUser is Map) {
      final normalized = rawUser.map(
        (key, value) => MapEntry(key.toString(), value),
      );

      final candidateKeys = <String>['nickname', 'nombre', 'name', 'correo'];
      for (final key in candidateKeys) {
        final value = (normalized[key] ?? '').toString().trim();
        if (value.isNotEmpty) {
          if (value.contains('@')) {
            return _fallbackNicknameFromEmail(value);
          }
          return value;
        }
      }
    }

    return _fallbackNicknameFromEmail(correo);
  }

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
      final rawUser = decodedRes['usuario'];
      if (rawUser is Map) {
        final normalizedUser = rawUser.map(
          (key, value) => MapEntry(key.toString(), value),
        );
        final imgUrl = (normalizedUser['img'] ?? '').toString();
        await storage.write(key: 'img', value: imgUrl);
      }

      final nickname = _nicknameFromUser(rawUser, correo);
      await storage.write(key: 'nickname', value: nickname);

      return null;
    }

    return null;
  }

  Future logout() async {
    await storage.delete(key: 'token');
    await storage.delete(key: 'img');
    await storage.delete(key: 'nickname');
    return;
  }

  Future<String> readImage() async {
    return await storage.read(key: 'img') ?? '';
  }

  Future<String> readNickname() async {
    final nickname = await storage.read(key: 'nickname');
    if (nickname == null || nickname.trim().isEmpty) {
      return 'anonimo';
    }

    return nickname.trim();
  }

  Future<bool> isLoggedIn() async {
    final token = await storage.read(key: 'token');
    return token != null && token.isNotEmpty;
  }
}
