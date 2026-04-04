import 'package:flutter/material.dart';
import 'package:liquid_swipe/liquid_swipe.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class LiquidCarousel extends StatefulWidget {
  const LiquidCarousel({super.key});

  @override
  State<LiquidCarousel> createState() => _LiquidCarouselState();
}

class _LiquidCarouselState extends State<LiquidCarousel> {
  int activeIndex = 0;
  final controller = LiquidController();

  final List<Map<String, dynamic>> movies = [
    {
      'title': 'Avengers',
      'color': Color.fromARGB(255, 179, 17, 17),
      'image':
          'https://i0.wp.com/codigoespagueti.com/wp-content/uploads/2019/04/avengers-endgame-resea-sin-spoilers-critica-opinion-review-comentario-pelicula-2019-portada.jpg',
      'rating': '9.2',
    },
    {
      'title': 'Interstellar',
      'color': Color.fromARGB(255, 74, 20, 140),
      'image': 'https://h13n.com/wp-content/uploads/2025/01/interestelar.webp',
      'rating': '8.9',
    },
    {
      'title': 'The Batman',
      'color': Color.fromARGB(255, 136, 14, 79),
      'image':
          'https://images.thedirect.com/media/article_full/the-batman-reviews.jpg',
      'rating': '8.5',
    },
    {
      'title': 'Maria la caprichosa',
      'color': Color.fromARGB(255, 207, 181, 30),
      'image':
          'https://images.produ.com/wp-content/uploads/2024/12/02181436/1280x720Prog-MariaLaCaprichosa.jpg',
      'rating': '8.7',
    },
  ];

  Widget _buildPage({
    required Color color,
    required String imageUrl,
    required String title,
    required String rating,
  }) {
    return Container(
      color: color,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          //Imagen de la pelicula
          Container(
            margin: EdgeInsets.symmetric(horizontal: 30),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black54,
                  blurRadius: 30,
                  offset: Offset(0, 15),
                ),
              ],
            ),

            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: FadeInImage(
                placeholder: AssetImage('assets/no-image.jpg'),
                image: NetworkImage(imageUrl),
                height: 380,

                width: 600,
                fit: BoxFit.cover,
              ),
            ),
          ),

          SizedBox(height: 30),

          //Título
          Text(
            title,
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          SizedBox(height: 10),

          //Rating
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.star, color: Colors.amber, size: 28),
              SizedBox(width: 6),
              Text(
                rating,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          LiquidSwipe(
            liquidController: controller,
            enableLoop: true,
            fullTransitionValue: 600,
            waveType: WaveType.liquidReveal,
            onPageChangeCallback: (index) {
              setState(() => activeIndex = index);
            },
            pages: movies
                .map(
                  (m) => _buildPage(
                    color: m['color'],
                    imageUrl: m['image'],
                    title: m['title'],
                    rating: m['rating'],
                  ),
                )
                .toList(),
          ),

          //Indicador de página
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Column(
              children: [
                AnimatedSmoothIndicator(
                  activeIndex: activeIndex,
                  count: movies.length,
                  effect: WormEffect(
                    dotColor: Colors.white38,
                    activeDotColor: Colors.white,
                    dotHeight: 10,
                    dotWidth: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
