import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:flutter_application_peliculas202601/models/tv_models.dart';
import 'package:flutter_application_peliculas202601/providers/movies_provider.dart';

class EpisodesScreen extends StatelessWidget {
  const EpisodesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final season = ModalRoute.of(context)!.settings.arguments as TvSeason;
    final provider = Provider.of<MoviesProvider>(context, listen: false);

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
              future: provider.getSeasonEpisodes(season.seasonNumber),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SizedBox(
                    height: 300,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF00E5FF),
                      ),
                    ),
                  );
                }

                if (snapshot.hasError || !snapshot.hasData) {
                  return const SizedBox(
                    height: 200,
                    child: Center(
                      child: Text(
                        'No se pudieron cargar los episodios.',
                        style: TextStyle(color: Colors.white38),
                      ),
                    ),
                  );
                }

                final episodes = snapshot.data!;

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
