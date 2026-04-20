import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'package:flutter_application_peliculas202601/models/models.dart';

class HeroesProvider extends ChangeNotifier {
  final String _baseUrlLocal = 'api-heroes.up.railway.app';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  String _lastSearchTerm = '';

  List<HeroeApi> heroes = [];
  List<HeroeApi> searchedHeroes = [];
  bool isLoadingHeroes = false;
  bool hasActiveSearch = false;
  bool isSearchingHeroes = false;

  HeroesProvider() {
    getHeroes();
  }

  List<HeroeApi> get heroesToShow => hasActiveSearch ? searchedHeroes : heroes;

  bool _isSuccessStatus(int statusCode) {
    return statusCode >= 200 && statusCode < 300;
  }

  dynamic _decodeBody(String body) {
    if (body.trim().isEmpty) return const <String, dynamic>{};

    try {
      return json.decode(body);
    } catch (_) {
      return const <String, dynamic>{};
    }
  }

  Future<Map<String, String>> _heroHeaders() async {
    final token = await _storage.read(key: 'token');

    final headers = <String, String>{'Content-Type': 'application/json'};
    if (token != null && token.isNotEmpty) {
      headers['x-token'] = token;
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  List<dynamic> _extractHeroes(dynamic decoded) {
    if (decoded is List) return decoded;
    if (decoded is! Map<String, dynamic>) return <dynamic>[];

    final data = decoded['data'];
    if (data is List) return data;
    return <dynamic>[];
  }

  HeroeApi? _extractHero(dynamic decoded) {
    if (decoded is! Map<String, dynamic>) return null;

    final data = decoded['data'];
    if (data is! Map<String, dynamic>) return null;

    return _toHero(data);
  }

  String _extractMessage(dynamic decoded, String fallback) {
    if (decoded is Map<String, dynamic>) {
      return (decoded['msg'] ?? decoded['message'] ?? fallback).toString();
    }
    return fallback;
  }

  HeroeApi _toHero(dynamic raw) {
    if (raw is! Map<String, dynamic>) {
      return HeroeApi(
        id: '',
        nombre: '',
        bio: '',
        img: '',
        aparicion: '',
        casa: '',
      );
    }

    return HeroeApi.fromMap(raw);
  }

  Future<void> getHeroes() async {
    isLoadingHeroes = true;
    notifyListeners();

    try {
      final url = Uri.https(_baseUrlLocal, '/api/mysql/heroes');
      final response = await http.get(url, headers: await _heroHeaders());
      final decoded = _decodeBody(response.body);

      final heroesList = _extractHeroes(decoded);
      heroes = heroesList
          .map(_toHero)
          .where((h) => h.nombre.isNotEmpty)
          .toList();
    } catch (_) {
      heroes = [];
    } finally {
      isLoadingHeroes = false;
      notifyListeners();
    }
  }

  Future<void> searchHeroes(String termino) async {
    final query = termino.trim();
    if (query.isEmpty) {
      _lastSearchTerm = '';
      hasActiveSearch = false;
      isSearchingHeroes = false;
      searchedHeroes = [];
      notifyListeners();
      return;
    }

    _lastSearchTerm = query;
    hasActiveSearch = true;
    isSearchingHeroes = true;
    notifyListeners();

    try {
      final url = Uri.parse(
        'https://$_baseUrlLocal/api/mysql/heroes/como/${Uri.encodeComponent(query)}',
      );
      final response = await http.get(url, headers: await _heroHeaders());
      final decoded = _decodeBody(response.body);

      final heroesList = _extractHeroes(decoded);
      searchedHeroes = heroesList
          .map(_toHero)
          .where((h) => h.nombre.isNotEmpty)
          .toList();
    } catch (_) {
      searchedHeroes = [];
    } finally {
      isSearchingHeroes = false;
      notifyListeners();
    }
  }

  Future<void> _refreshAfterMutation() async {
    await getHeroes();
    if (hasActiveSearch && _lastSearchTerm.isNotEmpty) {
      await searchHeroes(_lastSearchTerm);
    }
  }

  Future<String?> _executeMutation({
    required Future<http.Response> Function() request,
    required String fallbackError,
  }) async {
    try {
      final response = await request();
      final decoded = _decodeBody(response.body);

      if (_isSuccessStatus(response.statusCode)) {
        await _refreshAfterMutation();
        return null;
      }

      return _extractMessage(decoded, fallbackError);
    } catch (_) {
      return fallbackError;
    }
  }

  Future<HeroeApi?> getHeroById(String id) async {
    final heroId = id.trim();
    if (heroId.isEmpty) return null;

    try {
      final url = Uri.https(_baseUrlLocal, '/api/mysql/heroe/$heroId');
      final response = await http.get(url, headers: await _heroHeaders());

      if (!_isSuccessStatus(response.statusCode)) {
        return null;
      }

      final decoded = _decodeBody(response.body);
      return _extractHero(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<String?> createHero(HeroeApi hero) async {
    return _executeMutation(
      request: () async {
        final url = Uri.https(_baseUrlLocal, '/api/mysql/heroes');
        return http.post(
          url,
          headers: await _heroHeaders(),
          body: json.encode(hero.toMap()),
        );
      },
      fallbackError: 'No se pudo crear el heroe',
    );
  }

  Future<String?> updateHero(HeroeApi hero) async {
    final heroId = hero.id.trim();
    if (heroId.isEmpty) return 'No se pudo actualizar el heroe';

    return _executeMutation(
      request: () async {
        final url = Uri.https(_baseUrlLocal, '/api/mysql/heroes/$heroId');
        return http.put(
          url,
          headers: await _heroHeaders(),
          body: json.encode(hero.toMap()),
        );
      },
      fallbackError: 'No se pudo actualizar el heroe',
    );
  }

  Future<String?> deleteHero(String id) async {
    final heroId = id.trim();
    if (heroId.isEmpty) return 'No se pudo eliminar el heroe';

    return _executeMutation(
      request: () async {
        final url = Uri.https(_baseUrlLocal, '/api/mysql/heroes/$heroId');
        return http.delete(url, headers: await _heroHeaders());
      },
      fallbackError: 'No se pudo eliminar el heroe',
    );
  }
}
