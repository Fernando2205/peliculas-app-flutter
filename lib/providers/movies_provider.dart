import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import 'package:flutter_application_peliculas202601/models/models.dart';
import 'package:flutter_application_peliculas202601/models/tv_models.dart';

class MoviesProvider extends ChangeNotifier {
  final String _apiKey = dotenv.env['TMDB_API_KEY'] ?? '';
  final String _baseUrl = 'api.themoviedb.org';
  final String _language = 'es-ES';

  List<Movie> onDisplayMovies = [];
  List<Movie> popularMovies = [];
  List<Movie> upcomingMovies = [];

  Map<int, CreditsResponse> moviesCredits = {};

  static const int _rickAndMortyId = 60625;
  List<TvSeason> rickAndMortySeasons = [];
  Map<int, List<TvEpisode>> _seasonEpisodesCache = {};

  int _popularPage = 1;

  MoviesProvider() {
    print('MoviesProvider inicializado');

    getOnDisplayMovies();
    getPopularMovies();
    getUpcomingMovies();
    getRickAndMortySeasons();
  }

  Future<String> _getJsonData(String endpoint, [int page = 1]) async {
    final url = Uri.https(_baseUrl, endpoint, {
      'api_key': _apiKey,
      'language': _language,
      'page': '$page',
    });

    // Await the http get response, then decode the json-formatted response.
    final response = await http.get(url);
    return response.body;
  }

  Future<void> getOnDisplayMovies() async {
    final jsonData = await _getJsonData('3/movie/now_playing');
    final nowPlayingResponse = NowPlayingResponse.fromJson(jsonData);
    onDisplayMovies = nowPlayingResponse.results;
    notifyListeners();
  }

  Future<void> getUpcomingMovies() async {
    final jsonData = await _getJsonData('3/movie/upcoming');
    final response = NowPlayingResponse.fromJson(jsonData);
    upcomingMovies = response.results;
    notifyListeners();
  }

  Future<void> getPopularMovies() async {
    // _popularPage++;

    final jsonData = await _getJsonData('3/movie/popular', _popularPage);
    final popularResponse = PopularResponse.fromJson(jsonData);

    popularMovies = [...popularMovies, ...popularResponse.results];
    notifyListeners();
  }

  Future<CreditsResponse> getCredits(int movieId) async {
    if (moviesCredits.containsKey(movieId)) return moviesCredits[movieId]!;

    final jsonData = await _getJsonData('3/movie/$movieId/credits');
    final creditsResponse = CreditsResponse.fromJson(jsonData);

    moviesCredits[movieId] = creditsResponse;

    return creditsResponse;
  }

  Future<void> getRickAndMortySeasons() async {
    final jsonData = await _getJsonData('3/tv/$_rickAndMortyId');
    final showResponse = TvShowResponse.fromJson(jsonData);
    // Filtrar especiales (season_number == 0)
    rickAndMortySeasons = showResponse.seasons
        .where((s) => s.seasonNumber > 0)
        .toList();
    notifyListeners();
  }

  Future<List<TvEpisode>> getSeasonEpisodes(int seasonNumber) async {
    if (_seasonEpisodesCache.containsKey(seasonNumber)) {
      return _seasonEpisodesCache[seasonNumber]!;
    }
    final jsonData = await _getJsonData(
      '3/tv/$_rickAndMortyId/season/$seasonNumber',
    );
    final detail = TvSeasonDetail.fromJson(jsonData);
    _seasonEpisodesCache[seasonNumber] = detail.episodes;
    return detail.episodes;
  }
}
