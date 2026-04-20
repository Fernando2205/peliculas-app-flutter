import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:flutter_application_peliculas202601/models/tv_models.dart';
import 'package:flutter_application_peliculas202601/providers/movies_provider.dart';
import 'package:flutter_application_peliculas202601/services/tmdb_service.dart';
import 'package:flutter_application_peliculas202601/ui/app_texts.dart';
import 'package:flutter_application_peliculas202601/widgets/async_state_views.dart';

class EpisodesScreen extends StatefulWidget {
  const EpisodesScreen({super.key});

  @override
  State<EpisodesScreen> createState() => _EpisodesScreenState();
}

class _EpisodesScreenState extends State<EpisodesScreen> {
  TvSeason? _season;
  Future<List<TvEpisode>>? _episodesFuture;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is TvSeason) {
      _season = args;
      _episodesFuture = context.read<MoviesProvider>().getSeasonEpisodes(
        args.seasonNumber,
      );
    }

    _initialized = true;
  }

  String _episodesErrorMessage(Object error) {
    if (error is TmdbServiceException) return error.message;
    return 'No se pudieron cargar los episodios.';
  }

  void _retryEpisodes() {
    final season = _season;
    if (season == null) return;

    setState(() {
      _episodesFuture = context.read<MoviesProvider>().getSeasonEpisodes(
        season.seasonNumber,
      );
    });
  }

  Widget _buildEpisodesErrorState(Object error) {
    return AsyncCenteredState(
      title: AppTexts.episodesLoadErrorTitle,
      message: _episodesErrorMessage(error),
      icon: Icons.error_outline_rounded,
      iconColor: Colors.white54,
      height: 220,
      onRetry: _retryEpisodes,
      retryLabel: AppTexts.retry,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return const Scaffold(
        backgroundColor: Color(0xFF020C14),
        body: AsyncLoadingState(indicatorColor: Color(0xFF00E5FF)),
      );
    }

    final season = _season;
    final episodesFuture = _episodesFuture;
    if (season == null || episodesFuture == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF020C14),
        body: AsyncCenteredState(
          message: AppTexts.seasonNotFound,
          icon: Icons.tv_off_rounded,
          iconColor: Colors.white54,
          messageStyle: TextStyle(color: Colors.white70),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF020C14),
      body: CustomScrollView(
        slivers: [
          // ── App Bar con poster de la temporada ──
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: const Color(0xFF020C14),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 16, bottom: 14),
              title: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'RICK & MORTY',
                    style: TextStyle(
                      color: Color(0xFF00E5FF),
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2.5,
                    ),
                  ),
                  Text(
                    season.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${season.episodeCount} episodios',
                    style: const TextStyle(color: Colors.white38, fontSize: 10),
                  ),
                ],
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  FadeInImage(
                    placeholder: const AssetImage('assets/no-image.jpg'),
                    image: season.fullPosterPath != null
                        ? NetworkImage(season.fullPosterPath!) as ImageProvider
                        : const AssetImage('assets/no-image.jpg'),
                    fit: BoxFit.cover,
                  ),
                  // Degradado de abajo para legibilidad del título
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xFF020C14)],
                        stops: [0.4, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Lista de episodios ──
          SliverToBoxAdapter(
            child: FutureBuilder<List<TvEpisode>>(
              future: episodesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const AsyncLoadingState(
                    height: 300,
                    indicatorColor: Color(0xFF00E5FF),
                  );
                }

                if (snapshot.hasError) {
                  return _buildEpisodesErrorState(snapshot.error!);
                }

                if (!snapshot.hasData) {
                  return _buildEpisodesErrorState(
                    Exception(AppTexts.episodesNoData),
                  );
                }

                final episodes = snapshot.data!;

                if (episodes.isEmpty) {
                  return const AsyncCenteredState(
                    title: AppTexts.episodesEmptyTitle,
                    message: AppTexts.episodesEmptyMessage,
                    icon: Icons.tv_rounded,
                    iconColor: Colors.white54,
                    height: 180,
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  itemCount: episodes.length,
                  itemBuilder: (_, i) => _EpisodeCard(episode: episodes[i]),
                );
              },
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }
}

class _EpisodeCard extends StatelessWidget {
  const _EpisodeCard({required this.episode});

  final TvEpisode episode;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1B26),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF00E5FF).withValues(alpha: 0.08),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Still image
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(14),
              bottomLeft: Radius.circular(14),
            ),
            child: FadeInImage(
              placeholder: const AssetImage('assets/no-image.jpg'),
              image: episode.fullStillPath != null
                  ? NetworkImage(episode.fullStillPath!) as ImageProvider
                  : const AssetImage('assets/no-image.jpg'),
              width: 120,
              height: 116,
              fit: BoxFit.cover,
            ),
          ),

          // Info
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Número + rating
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFF00E5FF,
                          ).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Ep. ${episode.episodeNumber}',
                          style: const TextStyle(
                            color: Color(0xFF00E5FF),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (episode.voteAverage > 0) ...[
                        const Icon(
                          Icons.star_rounded,
                          color: Color(0xFFFBBF24),
                          size: 13,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          episode.voteAverage.toStringAsFixed(1),
                          style: const TextStyle(
                            color: Color(0xFFFBBF24),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Título
                  Text(
                    episode.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),

                  // Duración y fecha
                  Row(
                    children: [
                      if (episode.runtime != null) ...[
                        const Icon(
                          Icons.schedule_outlined,
                          color: Colors.white38,
                          size: 12,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${episode.runtime} min',
                          style: const TextStyle(
                            color: Colors.white38,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      if (episode.airDate != null &&
                          episode.airDate!.length >= 4)
                        Text(
                          episode.airDate!.substring(0, 4),
                          style: const TextStyle(
                            color: Colors.white24,
                            fontSize: 11,
                          ),
                        ),
                    ],
                  ),

                  // Overview
                  if (episode.overview.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      episode.overview,
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 11,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
