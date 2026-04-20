import 'package:http/http.dart' as http;

class TmdbServiceException implements Exception {
  const TmdbServiceException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class TmdbService {
  final String _apiKey;
  final String _baseUrl;
  final String _language;
  final http.Client _client;

  TmdbService({
    required String apiKey,
    String baseUrl = 'api.themoviedb.org',
    String language = 'es-ES',
    http.Client? client,
  }) : _apiKey = apiKey,
       _baseUrl = baseUrl,
       _language = language,
       _client = client ?? http.Client();

  Future<String> getJsonData(String endpoint, {int page = 1}) async {
    if (_apiKey.trim().isEmpty) {
      throw const TmdbServiceException('TMDB_API_KEY no configurada.');
    }

    final url = Uri.https(_baseUrl, endpoint, {
      'api_key': _apiKey,
      'language': _language,
      'page': '$page',
    });

    final response = await _client.get(url);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw TmdbServiceException(
        'TMDB respondio con error ${response.statusCode}.',
        statusCode: response.statusCode,
      );
    }

    return response.body;
  }

  void dispose() {
    _client.close();
  }
}
