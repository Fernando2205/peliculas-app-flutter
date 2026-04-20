import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:flutter_application_peliculas202601/models/models.dart';
import 'package:flutter_application_peliculas202601/providers/heroes_provider.dart';
import 'package:flutter_application_peliculas202601/providers/movies_provider.dart';
import 'package:flutter_application_peliculas202601/services/auth_service.dart';
import 'package:flutter_application_peliculas202601/ui/app_texts.dart';
import 'package:flutter_application_peliculas202601/widgets/async_state_views.dart';
import 'package:flutter_application_peliculas202601/widgets/hero_form_dialog.dart';
import 'package:flutter_application_peliculas202601/widgets/movies_showcase/widgets.dart';

class MoviesShowcaseScreen extends StatefulWidget {
  const MoviesShowcaseScreen({super.key});
  @override
  State<MoviesShowcaseScreen> createState() => _MoviesShowcaseScreenState();
}

class _MoviesShowcaseScreenState extends State<MoviesShowcaseScreen> {
  bool _isRefreshingHeroes = false;
  final _heroSearchController = TextEditingController();
  late final Future<String> _profileImageFuture;

  void _goToDetail(BuildContext context, Movie movie) {
    Navigator.pushNamed(context, 'detail', arguments: movie);
  }

  @override
  void initState() {
    super.initState();
    _profileImageFuture = context.read<AuthService>().readImage();
    context.read<HeroesProvider>().getHeroes();
  }

  @override
  void dispose() {
    _heroSearchController.dispose();
    super.dispose();
  }

  void _showFeedback(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<HeroeApi?> _showHeroDialog({HeroeApi? currentHero}) {
    return showHeroFormDialog(
      context,
      currentHero: currentHero,
      title: currentHero == null ? 'Crear Heroe' : 'Editar Heroe',
      saveButtonText: 'Guardar',
      imageButtonText: 'Cargar imagen',
      onFeedback: _showFeedback,
    );
  }

  Future<void> _createHero(HeroesProvider provider) async {
    final newHero = await _showHeroDialog();
    if (newHero == null) return;

    final error = await provider.createHero(newHero);
    _showFeedback(error ?? 'Heroe creado correctamente');
  }

  Future<void> _refreshHeroes(HeroesProvider provider) async {
    if (_isRefreshingHeroes) return;

    setState(() => _isRefreshingHeroes = true);
    final query = _heroSearchController.text.trim();

    if (query.isEmpty) {
      await provider.getHeroes();
    } else {
      await provider.searchHeroes(query);
    }

    if (!mounted) return;
    setState(() => _isRefreshingHeroes = false);
    _showFeedback('Heroes actualizados');
  }

  @override
  Widget build(BuildContext context) {
    final moviesProvider = Provider.of<MoviesProvider>(context);
    final heroesProvider = Provider.of<HeroesProvider>(context);

    final upcoming = moviesProvider.upcomingMovies;
    final popular = moviesProvider.popularMovies;
    final seasons = moviesProvider.rickAndMortySeasons;
    final heroes = heroesProvider.heroesToShow;
    final isLoadingHeroes = heroesProvider.isLoadingHeroes;
    final isLoadingMovies = moviesProvider.isLoadingHome;
    final moviesError = moviesProvider.homeErrorMessage;

    if (isLoadingMovies && upcoming.isEmpty) {
      return const Scaffold(
        backgroundColor: Color(0xFF0D0221),
        body: AsyncLoadingState(
          message: AppTexts.loadingMovies,
          indicatorColor: Colors.white38,
          messageStyle: TextStyle(color: Colors.white38, fontSize: 14),
        ),
      );
    }

    if (moviesError != null && moviesError.isNotEmpty && upcoming.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFF0D0221),
        body: AsyncCenteredState(
          title: AppTexts.homeLoadErrorTitle,
          message: moviesError,
          icon: Icons.wifi_off_rounded,
          iconColor: Colors.white54,
          horizontalPadding: 24,
          onRetry: () => moviesProvider.loadHomeData(),
          retryLabel: AppTexts.retry,
          messageStyle: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF02111B),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ShowcaseTopBar(
              profileImageFuture: _profileImageFuture,
              onOpenQrScanner: () => Navigator.pushNamed(context, 'qrScanner'),
              onOpenQrHistory: () =>
                  Navigator.pushNamed(context, 'qrReadsHistory'),
              onLogout: () async {
                final authService = Provider.of<AuthService>(
                  context,
                  listen: false,
                );
                await authService.logout();
                if (!context.mounted) return;
                Navigator.pushReplacementNamed(context, 'login');
              },
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    UpcomingSwiperSection(
                      movies: upcoming,
                      onMovieTap: (movie) => _goToDetail(context, movie),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        PopularSection(
                          movies: popular,
                          onMovieTap: (movie) => _goToDetail(context, movie),
                        ),
                        SeasonsSection(
                          seasons: seasons,
                          onSeasonTap: (season) => Navigator.pushNamed(
                            context,
                            'episodes',
                            arguments: season,
                          ),
                        ),
                        HeroesSection(
                          isSearchingHeroes: heroesProvider.isSearchingHeroes,
                          isRefreshingHeroes: _isRefreshingHeroes,
                          isLoadingHeroes: isLoadingHeroes,
                          heroes: heroes,
                          searchController: _heroSearchController,
                          onRefresh: () => _refreshHeroes(heroesProvider),
                          onCreate: () => _createHero(heroesProvider),
                          onSearchSubmitted: heroesProvider.searchHeroes,
                          onSearch: () => heroesProvider.searchHeroes(
                            _heroSearchController.text,
                          ),
                          onClearSearch: () {
                            _heroSearchController.clear();
                            heroesProvider.searchHeroes('');
                          },
                          onHeroTap: (hero) => Navigator.pushNamed(
                            context,
                            'heroDetail',
                            arguments: hero,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
