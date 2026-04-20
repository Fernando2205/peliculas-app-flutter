import 'package:flutter/material.dart';

import 'package:flutter_application_peliculas202601/models/models.dart';

class HeroesSection extends StatelessWidget {
  const HeroesSection({
    super.key,
    required this.isSearchingHeroes,
    required this.isRefreshingHeroes,
    required this.isLoadingHeroes,
    required this.heroes,
    required this.searchController,
    required this.onRefresh,
    required this.onCreate,
    required this.onSearchSubmitted,
    required this.onSearch,
    required this.onClearSearch,
    required this.onHeroTap,
  });

  final bool isSearchingHeroes;
  final bool isRefreshingHeroes;
  final bool isLoadingHeroes;
  final List<HeroeApi> heroes;
  final TextEditingController searchController;
  final VoidCallback onRefresh;
  final VoidCallback onCreate;
  final ValueChanged<String> onSearchSubmitted;
  final VoidCallback onSearch;
  final VoidCallback onClearSearch;
  final ValueChanged<HeroeApi> onHeroTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
                isSearchingHeroes ? '- Buscando...' : '',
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
                onPressed: isRefreshingHeroes ? null : onRefresh,
                icon: isRefreshingHeroes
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
                onPressed: onCreate,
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
                  controller: searchController,
                  style: const TextStyle(color: Colors.white),
                  onSubmitted: onSearchSubmitted,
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
                      onPressed: onClearSearch,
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
                    fillColor: Colors.white.withValues(alpha: 0.06),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: onSearch,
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
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10),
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
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: heroes.length,
              itemBuilder: (_, i) {
                final hero = heroes[i];
                final hasNetworkImage =
                    hero.img.startsWith('http://') ||
                    hero.img.startsWith('https://');
                return GestureDetector(
                  onTap: () => onHeroTap(hero),
                  child: Container(
                    width: 100,
                    margin: const EdgeInsets.only(right: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 140,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: hasNetworkImage
                                ? FadeInImage(
                                    placeholder: const AssetImage(
                                      'assets/no-image.jpg',
                                    ),
                                    image: NetworkImage(hero.img),
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                  )
                                : const Image(
                                    image: AssetImage('assets/no-image.jpg'),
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
    );
  }
}
