import 'dart:convert';

class TvShowResponse {
  final int id;
  final String name;
  final List<TvSeason> seasons;

  TvShowResponse({required this.id, required this.name, required this.seasons});

  factory TvShowResponse.fromJson(String str) =>
      TvShowResponse.fromMap(json.decode(str));

  factory TvShowResponse.fromMap(Map<String, dynamic> map) => TvShowResponse(
    id: map['id'],
    name: map['name'],
    seasons: List<TvSeason>.from(
      map['seasons'].map((s) => TvSeason.fromMap(s)),
    ),
  );
}

// ── Temporada ──

class TvSeason {
  final int id;
  final int seasonNumber;
  final String name;
  final int episodeCount;
  final String? posterPath;
  final String? overview;
  final double voteAverage;

  TvSeason({
    required this.id,
    required this.seasonNumber,
    required this.name,
    required this.episodeCount,
    this.posterPath,
    this.overview,
    required this.voteAverage,
  });

  String? get fullPosterPath {
    if (posterPath != null) return 'https://image.tmdb.org/t/p/w300$posterPath';
    return null;
  }

  factory TvSeason.fromMap(Map<String, dynamic> map) => TvSeason(
    id: map['id'],
    seasonNumber: map['season_number'],
    name: map['name'] ?? '',
    episodeCount: map['episode_count'] ?? 0,
    posterPath: map['poster_path'],
    overview: map['overview'],
    voteAverage: (map['vote_average'] ?? 0).toDouble(),
  );
}

// ── Detalle de temporada (contiene episodios) ──

class TvSeasonDetail {
  final int id;
  final String name;
  final int seasonNumber;
  final List<TvEpisode> episodes;

  TvSeasonDetail({
    required this.id,
    required this.name,
    required this.seasonNumber,
    required this.episodes,
  });

  factory TvSeasonDetail.fromJson(String str) =>
      TvSeasonDetail.fromMap(json.decode(str));

  factory TvSeasonDetail.fromMap(Map<String, dynamic> map) => TvSeasonDetail(
    id: map['id'] ?? 0,
    name: map['name'] ?? '',
    seasonNumber: map['season_number'] ?? 0,
    episodes: List<TvEpisode>.from(
      map['episodes'].map((e) => TvEpisode.fromMap(e)),
    ),
  );
}

// ── Episodio ──

class TvEpisode {
  final int id;
  final int episodeNumber;
  final int seasonNumber;
  final String name;
  final String overview;
  final String? stillPath;
  final String? airDate;
  final double voteAverage;
  final int? runtime;

  TvEpisode({
    required this.id,
    required this.episodeNumber,
    required this.seasonNumber,
    required this.name,
    required this.overview,
    this.stillPath,
    this.airDate,
    required this.voteAverage,
    this.runtime,
  });

  String? get fullStillPath {
    if (stillPath != null) return 'https://image.tmdb.org/t/p/w300$stillPath';
    return null;
  }

  factory TvEpisode.fromMap(Map<String, dynamic> map) => TvEpisode(
    id: map['id'],
    episodeNumber: map['episode_number'],
    seasonNumber: map['season_number'],
    name: map['name'] ?? '',
    overview: map['overview'] ?? '',
    stillPath: map['still_path'],
    airDate: map['air_date'],
    voteAverage: (map['vote_average'] ?? 0).toDouble(),
    runtime: map['runtime'],
  );
}
