import 'package:flutter/material.dart';
import 'package:liquid_swipe/liquid_swipe.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import 'package:flutter_application_peliculas202601/models/models.dart';

class UpcomingSwiperSection extends StatefulWidget {
  const UpcomingSwiperSection({
    super.key,
    required this.movies,
    required this.onMovieTap,
  });

  final List<Movie> movies;
  final ValueChanged<Movie> onMovieTap;

  @override
  State<UpcomingSwiperSection> createState() => _UpcomingSwiperSectionState();
}

class _UpcomingSwiperSectionState extends State<UpcomingSwiperSection> {
  int _activeIndex = 0;
  final _controller = LiquidController();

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

  List<Movie> get _pages {
    return widget.movies.length > 8 ? widget.movies.sublist(0, 8) : widget.movies;
  }

  Widget _buildPage({
    required Movie movie,
    required Color accentColor,
  }) {
    return Container(
      color: _bgColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => widget.onMovieTap(movie),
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
                          ? NetworkImage(movie.fullBackdropPath!) as ImageProvider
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
                    if (movie.releaseDate != null && movie.releaseDate!.length >= 4)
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
    final pages = _pages;
    if (pages.isEmpty) return const SizedBox.shrink();

    final swiperHeight = MediaQuery.of(context).size.height * 0.42;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 24, bottom: 20),
          child: Text(
            'PRÓXIMOS ESTRENOS',
            style: TextStyle(
              color: _accentColors[_activeIndex % _accentColors.length]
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
                  setState(() => _activeIndex = index % pages.length);
                },
                pages: pages.asMap().entries.map((entry) {
                  final i = entry.key;
                  final movie = entry.value;
                  return _buildPage(
                    movie: movie,
                    accentColor: _accentColors[i % _accentColors.length],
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
      ],
    );
  }
}
