import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_peliculas202601/models/models.dart';
import 'package:flutter_application_peliculas202601/providers/movies_provider.dart';
import 'package:flutter_application_peliculas202601/services/tmdb_service.dart';
import 'package:flutter_application_peliculas202601/ui/app_texts.dart';
import 'package:flutter_application_peliculas202601/widgets/async_state_views.dart';

class DetailsScreen extends StatefulWidget {
  const DetailsScreen({super.key});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  Movie? _movie;
  Future<CreditsResponse>? _creditsFuture;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Movie) {
      _movie = args;
      _creditsFuture = context.read<MoviesProvider>().getCredits(args.id);
    }

    _initialized = true;
  }

  String _creditsErrorMessage(Object error) {
    if (error is TmdbServiceException) return error.message;
    return 'No se pudo cargar el reparto.';
  }

  void _retryCredits() {
    final movie = _movie;
    if (movie == null) return;

    setState(() {
      _creditsFuture = context.read<MoviesProvider>().getCredits(movie.id);
    });
  }

  Widget _buildCreditsErrorState(Object error) {
    return AsyncCardState(
      title: AppTexts.creditsLoadErrorTitle,
      message: _creditsErrorMessage(error),
      onRetry: _retryCredits,
      retryLabel: AppTexts.retry,
    );
  }

  Widget _buildCreditsSection() {
    final future = _creditsFuture;
    if (future == null) {
      return const Text(
        AppTexts.creditsNoData,
        style: TextStyle(color: Colors.white38),
      );
    }

    return FutureBuilder<CreditsResponse>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const AsyncLoadingState(
            height: 90,
            indicatorColor: Colors.white24,
          );
        }

        if (snapshot.hasError) {
          return _buildCreditsErrorState(snapshot.error!);
        }

        if (!snapshot.hasData) {
          return _buildCreditsErrorState(Exception('Sin datos de reparto.'));
        }

        final credits = snapshot.data!;

        final directors = credits.crew
            .where((c) => c.job == 'Director')
            .toList();
        final writers = credits.crew
            .where(
              (c) =>
                  c.job == 'Screenplay' ||
                  c.job == 'Writer' ||
                  c.job == 'Story',
            )
            .toList();

        final displayCast = credits.cast.length > 15
            ? credits.cast.sublist(0, 15)
            : credits.cast;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (directors.isNotEmpty || writers.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                child: Column(
                  children: [
                    if (directors.isNotEmpty)
                      _CrewRow(
                        icon: Icons.movie_creation_outlined,
                        label: directors.length > 1 ? 'DIRECCION' : 'DIRECTOR',
                        names: directors.map((d) => d.name).join(', '),
                      ),
                    if (directors.isNotEmpty && writers.isNotEmpty)
                      const Divider(color: Colors.white12, height: 20),
                    if (writers.isNotEmpty)
                      _CrewRow(
                        icon: Icons.edit_note_outlined,
                        label: writers.length > 1 ? 'GUIONISTAS' : 'GUIONISTA',
                        names: writers.map((w) => w.name).toSet().join(', '),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
            const Text(
              'REPARTO',
              style: TextStyle(
                color: Colors.white38,
                fontSize: 11,
                letterSpacing: 2.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            if (displayCast.isEmpty)
              const Text(
                AppTexts.castUnavailable,
                style: TextStyle(color: Colors.white38),
              )
            else
              SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: displayCast.length,
                  itemBuilder: (_, i) {
                    final actor = displayCast[i];
                    return Container(
                      width: 72,
                      margin: const EdgeInsets.only(right: 14),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 34,
                            backgroundColor: Colors.white12,
                            backgroundImage: actor.profilePath != null
                                ? NetworkImage(
                                    'https://image.tmdb.org/t/p/w200${actor.profilePath}',
                                  )
                                : null,
                            child: actor.profilePath == null
                                ? const Icon(
                                    Icons.person,
                                    color: Colors.white38,
                                    size: 30,
                                  )
                                : null,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            actor.name,
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 10,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final movie = _movie;
    if (!_initialized) {
      return const Scaffold(
        backgroundColor: Color(0xFF0A0A0F),
        body: AsyncLoadingState(indicatorColor: Colors.white24),
      );
    }

    if (movie == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF0A0A0F),
        body: AsyncCenteredState(
          message: AppTexts.movieNotFound,
          icon: Icons.movie_outlined,
          iconColor: Colors.white54,
          messageStyle: TextStyle(color: Colors.white70),
        ),
      );
    }

    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      body: CustomScrollView(
        slivers: [
          // ── AppBar con backdrop ──
          SliverAppBar(
            expandedHeight: size.height * 0.44,
            pinned: true,
            backgroundColor: const Color(0xFF0A0A0F),
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Colors.black45,
                child: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: Colors.white,
                    size: 16,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  FadeInImage(
                    placeholder: const AssetImage('assets/no-image.jpg'),
                    image: movie.fullBackdropPath != null
                        ? NetworkImage(movie.fullBackdropPath!) as ImageProvider
                        : const AssetImage('assets/no-image.jpg'),
                    fit: BoxFit.cover,
                  ),
                  // Degradado inferior hacia el fondo oscuro
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xFF0A0A0F)],
                        stops: [0.55, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Contenido ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Fila: Rating + Año + Idioma
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFFFD700),
                        size: 20,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        movie.voteAverage.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Color(0xFFFFD700),
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '(${movie.voteCount} votos)',
                        style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 12,
                        ),
                      ),
                      const Spacer(),
                      if (movie.releaseDate != null &&
                          movie.releaseDate!.isNotEmpty)
                        Text(
                          movie.releaseDate!.substring(0, 4),
                          style: const TextStyle(
                            color: Colors.white38,
                            fontSize: 13,
                          ),
                        ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white12,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          movie.originalLanguage.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Título principal
                  Text(
                    movie.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.3,
                    ),
                  ),

                  // Título original (si difiere)
                  if (movie.originalTitle != movie.title) ...[
                    const SizedBox(height: 4),
                    Text(
                      movie.originalTitle,
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF22D3EE),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => Navigator.pushNamed(
                        context,
                        'movieQrGenerate',
                        arguments: movie,
                      ),
                      icon: const Icon(Icons.qr_code_2_rounded),
                      label: const Text('Generar QR para recomendar'),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ── Sinopsis ──
                  const Text(
                    'SINOPSIS',
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 11,
                      letterSpacing: 2.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    movie.overview.isEmpty
                        ? 'Sin descripción disponible.'
                        : movie.overview,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14.5,
                      height: 1.65,
                    ),
                  ),

                  const SizedBox(height: 28),

                  // ── Popularidad ──
                  Row(
                    children: [
                      const Icon(
                        Icons.trending_up,
                        color: Colors.white24,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Popularidad: ${movie.popularity.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // ── Equipo creativo + Reparto ──
                  _buildCreditsSection(),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CrewRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String names;

  const _CrewRow({
    required this.icon,
    required this.label,
    required this.names,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFFFFD700), size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 10,
                  letterSpacing: 1.8,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                names,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
