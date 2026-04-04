import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:liquid_swipe/liquid_swipe.dart';
import 'package:provider/provider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import 'package:flutter_application_peliculas202601/models/models.dart';
import 'package:flutter_application_peliculas202601/providers/heroes_provider.dart';
import 'package:flutter_application_peliculas202601/providers/movies_provider.dart';
import 'package:flutter_application_peliculas202601/services/auth_service.dart';
import 'package:flutter_application_peliculas202601/services/imgbb_service.dart';

class MoviesShowcaseScreen extends StatefulWidget {
  const MoviesShowcaseScreen({super.key});
  @override
  State<MoviesShowcaseScreen> createState() => _MoviesShowcaseScreenState();
}

class _MoviesShowcaseScreenState extends State<MoviesShowcaseScreen> {
  int _activeIndex = 0;
  bool _isRefreshingHeroes = false;
  final _controller = LiquidController();
  final _heroSearchController = TextEditingController();

  static const Color _bgColor = Color(0xFF02111B);

  static const List<Color> _accentColors = [
    Color(0xFFA78BFA),
    Color(0xFF60A5FA),
    Color(0xFFF87171),
    Color(0xFF34D399),
    Color(0xFFFBBF24),
    Color(0xFF22D3EE),
    Color(0xFFC084FC),
    Color(0xFF4ADE80),
  ];

  void _goToDetail(BuildContext context, Movie movie) {
    Navigator.pushNamed(context, 'detail', arguments: movie);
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

  Future<HeroeApi?> _showHeroDialog({HeroeApi? currentHero}) async {
    final nombreCtrl = TextEditingController(text: currentHero?.nombre ?? '');
    final bioCtrl = TextEditingController(text: currentHero?.bio ?? '');
    final imgCtrl = TextEditingController(text: currentHero?.img ?? '');
    final aparicionCtrl = TextEditingController(
      text: currentHero?.aparicion ?? '',
    );
    final casaCtrl = TextEditingController(text: currentHero?.casa ?? '');
    final imagePicker = ImagePicker();

    var isUploadingImage = false;

    final result = await showDialog<HeroeApi>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final hasNetworkImage =
                imgCtrl.text.startsWith('http://') ||
                imgCtrl.text.startsWith('https://');

            Future<void> pickAparicionDate() async {
              final initialDate =
                  DateTime.tryParse(aparicionCtrl.text) ?? DateTime(2000, 1, 1);
              final picked = await showDatePicker(
                context: dialogContext,
                initialDate: initialDate,
                firstDate: DateTime(1900),
                lastDate: DateTime.now().add(const Duration(days: 3650)),
              );

              if (picked == null) return;

              final formatted =
                  '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
              aparicionCtrl.text = formatted;
              setDialogState(() {});
            }

            Future<ImageSource?> selectImageSource() {
              return showModalBottomSheet<ImageSource>(
                context: dialogContext,
                backgroundColor: const Color(0xFF0F1722),
                builder: (sheetContext) {
                  return SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          leading: const Icon(
                            Icons.photo_camera_outlined,
                            color: Colors.white70,
                          ),
                          title: const Text(
                            'Tomar foto',
                            style: TextStyle(color: Colors.white),
                          ),
                          onTap: () =>
                              Navigator.pop(sheetContext, ImageSource.camera),
                        ),
                        ListTile(
                          leading: const Icon(
                            Icons.photo_library_outlined,
                            color: Colors.white70,
                          ),
                          title: const Text(
                            'Elegir de galería',
                            style: TextStyle(color: Colors.white),
                          ),
                          onTap: () =>
                              Navigator.pop(sheetContext, ImageSource.gallery),
                        ),
                      ],
                    ),
                  );
                },
              );
            }

            Future<void> pickAndUploadImage() async {
              final source = await selectImageSource();
              if (source == null) return;

              final photo = await imagePicker.pickImage(
                source: source,
                imageQuality: 80,
              );

              if (photo == null) return;
              if (!mounted || !dialogContext.mounted) return;

              setDialogState(() => isUploadingImage = true);
              final uploadedUrl = await ImgbbService.uploadImage(photo);
              if (!mounted || !dialogContext.mounted) return;
              setDialogState(() => isUploadingImage = false);

              if (uploadedUrl != null && uploadedUrl.isNotEmpty) {
                if (!mounted || !dialogContext.mounted) return;
                imgCtrl.text = uploadedUrl;
                setDialogState(() {});
                _showFeedback('Imagen subida correctamente');
              } else {
                _showFeedback('No se pudo subir la imagen');
              }
            }

            return PopScope(
              canPop: true,
              onPopInvokedWithResult: (didPop, _) {
                if (didPop) {
                  FocusScope.of(dialogContext).unfocus();
                }
              },
              child: AlertDialog(
                backgroundColor: const Color(0xFF0F1722),
                title: Text(
                  currentHero == null ? 'Crear Heroe' : 'Editar Heroe',
                  style: const TextStyle(color: Colors.white),
                ),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: nombreCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Nombre',
                          labelStyle: TextStyle(color: Colors.white60),
                        ),
                      ),
                      TextField(
                        controller: casaCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Casa',
                          labelStyle: TextStyle(color: Colors.white60),
                        ),
                      ),
                      TextField(
                        controller: aparicionCtrl,
                        readOnly: true,
                        onTap: pickAparicionDate,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'Aparicion (YYYY-MM-DD)',
                          labelStyle: const TextStyle(color: Colors.white60),
                          suffixIcon: IconButton(
                            onPressed: pickAparicionDate,
                            icon: const Icon(
                              Icons.calendar_today_rounded,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                      TextField(
                        controller: bioCtrl,
                        maxLines: 3,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Bio',
                          labelStyle: TextStyle(color: Colors.white60),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: Colors.white10,
                              shape: BoxShape.circle,
                              image: hasNetworkImage
                                  ? DecorationImage(
                                      image: NetworkImage(imgCtrl.text),
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                            ),
                            child: isUploadingImage
                                ? const Center(
                                    child: SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Color(0xFFA78BFA),
                                      ),
                                    ),
                                  )
                                : (!hasNetworkImage
                                      ? const Icon(
                                          Icons.image_rounded,
                                          color: Colors.white54,
                                        )
                                      : null),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: isUploadingImage
                                  ? null
                                  : pickAndUploadImage,
                              icon: const Icon(Icons.upload_rounded),
                              label: const Text('Cargar imagen'),
                            ),
                          ),
                        ],
                      ),
                      if (isUploadingImage)
                        const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFFA78BFA),
                                ),
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Subiendo imagen...',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: imgCtrl,
                        readOnly: true,
                        style: const TextStyle(color: Colors.white70),
                        decoration: const InputDecoration(
                          labelText: 'URL Imagen (solo lectura)',
                          labelStyle: TextStyle(color: Colors.white60),
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: isUploadingImage
                        ? null
                        : () {
                            FocusScope.of(dialogContext).unfocus();
                            Navigator.pop(dialogContext);
                          },
                    child: const Text('Cancelar'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (isUploadingImage) return;
                      if (nombreCtrl.text.trim().isEmpty) return;
                      FocusScope.of(dialogContext).unfocus();
                      Navigator.pop(
                        dialogContext,
                        HeroeApi(
                          id: currentHero?.id ?? '',
                          nombre: nombreCtrl.text.trim(),
                          bio: bioCtrl.text.trim(),
                          img: imgCtrl.text.trim(),
                          aparicion: aparicionCtrl.text.trim(),
                          casa: casaCtrl.text.trim(),
                        ),
                      );
                    },
                    child: const Text('Guardar'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    return result;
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

  Widget _buildPage({
    required Movie movie,
    required Color accentColor,
    required BuildContext outerContext,
  }) {
    return Container(
      color: _bgColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => _goToDetail(outerContext, movie),
            child: Container(
              height: 220,
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.25),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    FadeInImage(
                      placeholder: const AssetImage('assets/no-image.jpg'),
                      image: movie.fullBackdropPath != null
                          ? NetworkImage(movie.fullBackdropPath!)
                                as ImageProvider
                          : const AssetImage('assets/no-image.jpg'),
                      fit: BoxFit.cover,
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            _bgColor.withValues(alpha: 0.85),
                          ],
                          stops: const [0.45, 1.0],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 12,
                      right: 14,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: accentColor.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.play_circle_outline,
                              color: accentColor,
                              size: 15,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Ver detalles',
                              style: TextStyle(
                                color: accentColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.star_rounded, color: accentColor, size: 17),
                    const SizedBox(width: 4),
                    Text(
                      movie.voteAverage.toStringAsFixed(1),
                      style: TextStyle(
                        color: accentColor,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 14),
                    if (movie.releaseDate != null &&
                        movie.releaseDate!.length >= 4)
                      Text(
                        movie.releaseDate!.substring(0, 4),
                        style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 13,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  movie.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  movie.overview.isEmpty
                      ? 'Sin descripción disponible.'
                      : movie.overview,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 12.5,
                    height: 1.5,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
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

    if (upcoming.isEmpty) {
      return const Scaffold(
        backgroundColor: Color(0xFF0D0221),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Colors.white38),
              SizedBox(height: 16),
              Text(
                'Cargando películas...',
                style: TextStyle(color: Colors.white38, fontSize: 14),
              ),
            ],
          ),
        ),
      );
    }

    final pages = upcoming.length > 8 ? upcoming.sublist(0, 8) : upcoming;
    final swiperHeight = MediaQuery.of(context).size.height * 0.42;

    return Scaffold(
      backgroundColor: const Color(0xFF02111B),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 10, 15, 5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  FutureBuilder<String>(
                    future: Provider.of<AuthService>(
                      context,
                      listen: false,
                    ).readImage(),
                    builder: (context, snapshot) {
                      final imgUrl = snapshot.data ?? '';
                      return Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(
                              0xFFA78BFA,
                            ).withValues(alpha: 0.5),
                            width: 1.5,
                          ),
                          image: imgUrl.isNotEmpty
                              ? DecorationImage(
                                  image: NetworkImage(imgUrl),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: imgUrl.isEmpty
                            ? const Icon(
                                Icons.person,
                                color: Color(0xFFA78BFA),
                                size: 20,
                              )
                            : null,
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(
                      Icons.logout_rounded,
                      color: Colors.white70,
                    ),
                    onPressed: () async {
                      final authService = Provider.of<AuthService>(
                        context,
                        listen: false,
                      );
                      await authService.logout();
                      if (!context.mounted) return;
                      Navigator.pushReplacementNamed(context, 'login');
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 24, bottom: 20),
                      child: Text(
                        'PRÓXIMOS ESTRENOS',
                        style: TextStyle(
                          color:
                              _accentColors[_activeIndex % _accentColors.length]
                                  .withValues(alpha: 0.9),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2.5,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: swiperHeight,
                      child: Stack(
                        children: [
                          LiquidSwipe(
                            liquidController: _controller,
                            enableLoop: true,
                            fullTransitionValue: 600,
                            waveType: WaveType.liquidReveal,
                            onPageChangeCallback: (index) {
                              setState(
                                () => _activeIndex = index % pages.length,
                              );
                            },
                            pages: pages.asMap().entries.map((entry) {
                              final i = entry.key;
                              final movie = entry.value;
                              return _buildPage(
                                movie: movie,
                                accentColor:
                                    _accentColors[i % _accentColors.length],
                                outerContext: context,
                              );
                            }).toList(),
                          ),
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: AnimatedSmoothIndicator(
                                activeIndex: _activeIndex,
                                count: pages.length,
                                effect: const WormEffect(
                                  dotColor: Colors.white24,
                                  activeDotColor: Colors.white70,
                                  dotHeight: 7,
                                  dotWidth: 7,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        if (popular.isNotEmpty) ...[
                          const Padding(
                            padding: EdgeInsets.only(left: 24, bottom: 10),
                            child: Text(
                              'POPULARES',
                              style: TextStyle(
                                color: Colors.white38,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2.5,
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 140,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              itemCount: popular.length > 20
                                  ? 20
                                  : popular.length,
                              itemBuilder: (_, i) {
                                final pop = popular[i];
                                return GestureDetector(
                                  onTap: () => _goToDetail(context, pop),
                                  child: Container(
                                    width: 100,
                                    margin: const EdgeInsets.only(right: 10),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Colors.black54,
                                          blurRadius: 8,
                                          offset: Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: FadeInImage(
                                        placeholder: const AssetImage(
                                          'assets/no-image.jpg',
                                        ),
                                        image: pop.fullPosterImg != null
                                            ? NetworkImage(pop.fullPosterImg!)
                                                  as ImageProvider
                                            : const AssetImage(
                                                'assets/no-image.jpg',
                                              ),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                        if (seasons.isNotEmpty) ...[
                          const Padding(
                            padding: EdgeInsets.only(left: 24, bottom: 10),
                            child: Row(
                              children: [
                                Text(
                                  'RICK & MORTY',
                                  style: TextStyle(
                                    color: Color(0xFF00E5FF),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 2.5,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Text(
                                  '— Temporadas',
                                  style: TextStyle(
                                    color: Colors.white24,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 160,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              itemCount: seasons.length,
                              itemBuilder: (_, i) {
                                final season = seasons[i];
                                return GestureDetector(
                                  onTap: () => Navigator.pushNamed(
                                    context,
                                    'episodes',
                                    arguments: season,
                                  ),
                                  child: Container(
                                    width: 100,
                                    margin: const EdgeInsets.only(right: 12),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            child: FadeInImage(
                                              placeholder: const AssetImage(
                                                'assets/no-image.jpg',
                                              ),
                                              image:
                                                  season.fullPosterPath != null
                                                  ? NetworkImage(
                                                          season
                                                              .fullPosterPath!,
                                                        )
                                                        as ImageProvider
                                                  : const AssetImage(
                                                      'assets/no-image.jpg',
                                                    ),
                                              fit: BoxFit.cover,
                                              width: double.infinity,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          season.name,
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          '${season.episodeCount} eps',
                                          style: const TextStyle(
                                            color: Colors.white38,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                        Padding(
                          padding: const EdgeInsets.only(left: 24, bottom: 10),
                          child: Row(
                            children: [
                              const Text(
                                'HEROES',
                                style: TextStyle(
                                  color: Color(0xFFA78BFA),
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 2.5,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                heroesProvider.isSearchingHeroes
                                    ? '- Buscando...'
                                    : '',
                                style: const TextStyle(
                                  color: Colors.white24,
                                  fontSize: 11,
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                iconSize: 20,
                                padding: EdgeInsets.zero,
                                visualDensity: VisualDensity.compact,
                                constraints: const BoxConstraints.tightFor(
                                  width: 34,
                                  height: 34,
                                ),
                                onPressed: _isRefreshingHeroes
                                    ? null
                                    : () => _refreshHeroes(heroesProvider),
                                icon: _isRefreshingHeroes
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 1.8,
                                          color: Colors.white70,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.refresh_rounded,
                                        color: Colors.white70,
                                        size: 20,
                                      ),
                                tooltip: 'Actualizar heroes',
                              ),
                              IconButton(
                                iconSize: 20,
                                padding: EdgeInsets.zero,
                                visualDensity: VisualDensity.compact,
                                constraints: const BoxConstraints.tightFor(
                                  width: 34,
                                  height: 34,
                                ),
                                onPressed: () => _createHero(heroesProvider),
                                icon: const Icon(
                                  Icons.add_circle_rounded,
                                  color: Color(0xFFA78BFA),
                                  size: 20,
                                ),
                                tooltip: 'Crear heroe',
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _heroSearchController,
                                  style: const TextStyle(color: Colors.white),
                                  onSubmitted: heroesProvider.searchHeroes,
                                  decoration: InputDecoration(
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    hintText: 'Buscar heroe por termino...',
                                    hintStyle: const TextStyle(
                                      color: Colors.white38,
                                      fontSize: 13,
                                    ),
                                    prefixIcon: const Icon(
                                      Icons.search_rounded,
                                      color: Colors.white54,
                                      size: 20,
                                    ),
                                    prefixIconConstraints: const BoxConstraints(
                                      minWidth: 36,
                                      minHeight: 36,
                                    ),
                                    suffixIcon: IconButton(
                                      onPressed: () {
                                        _heroSearchController.clear();
                                        heroesProvider.searchHeroes('');
                                      },
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        color: Colors.white38,
                                      ),
                                    ),
                                    suffixIconConstraints: const BoxConstraints(
                                      minWidth: 36,
                                      minHeight: 36,
                                    ),
                                    filled: true,
                                    fillColor: Colors.white.withValues(
                                      alpha: 0.06,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                onPressed: () => heroesProvider.searchHeroes(
                                  _heroSearchController.text,
                                ),
                                icon: const Icon(
                                  Icons.arrow_forward_rounded,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (isLoadingHeroes && heroes.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFFA78BFA),
                              ),
                            ),
                          )
                        else if (heroes.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 10,
                            ),
                            child: Text(
                              'No hay heroes para mostrar.',
                              style: TextStyle(color: Colors.white38),
                            ),
                          )
                        else
                          SizedBox(
                            height: 160,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              itemCount: heroes.length,
                              itemBuilder: (_, i) {
                                final hero = heroes[i];
                                final hasNetworkImage =
                                    hero.img.startsWith('http://') ||
                                    hero.img.startsWith('https://');
                                return GestureDetector(
                                  onTap: () => Navigator.pushNamed(
                                    context,
                                    'heroDetail',
                                    arguments: hero,
                                  ),
                                  child: Container(
                                    width: 100,
                                    margin: const EdgeInsets.only(right: 12),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          height: 140,
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            child: hasNetworkImage
                                                ? FadeInImage(
                                                    placeholder:
                                                        const AssetImage(
                                                          'assets/no-image.jpg',
                                                        ),
                                                    image: NetworkImage(
                                                      hero.img,
                                                    ),
                                                    fit: BoxFit.cover,
                                                    width: double.infinity,
                                                  )
                                                : const Image(
                                                    image: AssetImage(
                                                      'assets/no-image.jpg',
                                                    ),
                                                    fit: BoxFit.cover,
                                                    width: double.infinity,
                                                  ),
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          hero.nombre,
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        const SizedBox(height: 40),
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
