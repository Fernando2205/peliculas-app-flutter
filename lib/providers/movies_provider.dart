import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:flutter_application_peliculas202601/models/models.dart';
import 'package:flutter_application_peliculas202601/models/tv_models.dart';
import 'package:flutter_application_peliculas202601/services/tmdb_service.dart';

class MoviesProvider extends ChangeNotifier {
  final TmdbService _tmdbService;
  final bool _ownsTmdbService;

  List<Movie> onDisplayMovies = [];
  List<Movie> popularMovies = [];
  List<Movie> upcomingMovies = [];

  final Map<int, CreditsResponse> moviesCredits = {};

  static const int _rickAndMortyId = 60625;
  List<TvSeason> rickAndMortySeasons = [];
  final Map<int, List<TvEpisode>> _seasonEpisodesCache = {};

  int _popularPage = 1;
  bool isLoadingHome = false;
  String? homeErrorMessage;

  bool get hasHomeError =>
      homeErrorMessage != null && homeErrorMessage!.trim().isNotEmpty;

  MoviesProvider({TmdbService? tmdbService})
    : _tmdbService =
          tmdbService ?? TmdbService(apiKey: dotenv.env['TMDB_API_KEY'] ?? ''),
      _ownsTmdbService = tmdbService == null {
    loadHomeData();
  }

  String _resolveHomeErrorMessage(Object error) {
    if (error is TmdbServiceException) return error.message;
    return 'No se pudieron cargar las peliculas.';
  }

  Future<void> loadHomeData() async {
    isLoadingHome = true;
    homeErrorMessage = null;
    notifyListeners();

    try {
      await Future.wait([
        getOnDisplayMovies(notify: false),
        getPopularMovies(reset: true, notify: false),
        getUpcomingMovies(notify: false),
        getRickAndMortySeasons(notify: false),
      ]);
    } catch (error) {
      homeErrorMessage = _resolveHomeErrorMessage(error);
    } finally {
      isLoadingHome = false;
      notifyListeners();
    }
  }

  Future<void> getOnDisplayMovies({bool notify = true}) async {
    final jsonData = await _tmdbService.getJsonData('3/movie/now_playing');
    final nowPlayingResponse = NowPlayingResponse.fromJson(jsonData);
    onDisplayMovies = nowPlayingResponse.results;
    if (notify) notifyListeners();
  }

  Future<void> getUpcomingMovies({bool notify = true}) async {
    final jsonData = await _tmdbService.getJsonData('3/movie/upcoming');
    final response = NowPlayingResponse.fromJson(jsonData);
    upcomingMovies = response.results;
    if (notify) notifyListeners();
  }

  Future<void> getPopularMovies({
    bool reset = false,
    bool notify = true,
  }) async {
    if (reset) {
      _popularPage = 1;
      popularMovies = [];
    }

    final currentPage = _popularPage;

    final jsonData = await _tmdbService.getJsonData(
      '3/movie/popular',
      page: currentPage,
    );
    final popularResponse = PopularResponse.fromJson(jsonData);

    popularMovies = [...popularMovies, ...popularResponse.results];
    _popularPage = currentPage + 1;

    if (notify) notifyListeners();
  }

  Future<CreditsResponse> getCredits(int movieId) async {
    if (moviesCredits.containsKey(movieId)) return moviesCredits[movieId]!;

    final jsonData = await _tmdbService.getJsonData('3/movie/$movieId/credits');
    final creditsResponse = CreditsResponse.fromJson(jsonData);

    moviesCredits[movieId] = creditsResponse;

    return creditsResponse;
  }

  Future<void> getRickAndMortySeasons({bool notify = true}) async {
    final jsonData = await _tmdbService.getJsonData('3/tv/$_rickAndMortyId');
    final showResponse = TvShowResponse.fromJson(jsonData);
    // Filtrar especiales (season_number == 0)
    rickAndMortySeasons = showResponse.seasons
        .where((s) => s.seasonNumber > 0)
        .toList();
    if (notify) notifyListeners();
  }

  Future<List<TvEpisode>> getSeasonEpisodes(int seasonNumber) async {
    if (_seasonEpisodesCache.containsKey(seasonNumber)) {
      return _seasonEpisodesCache[seasonNumber]!;
    }
    final jsonData = await _tmdbService.getJsonData(
      '3/tv/$_rickAndMortyId/season/$seasonNumber',
    );
    final detail = TvSeasonDetail.fromJson(jsonData);
    _seasonEpisodesCache[seasonNumber] = detail.episodes;
    return detail.episodes;
  }

  @override
  void dispose() {
    if (_ownsTmdbService) {
      _tmdbService.dispose();
    }
    super.dispose();
  }
}
