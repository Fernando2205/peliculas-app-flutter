//stle

import 'package:flutter/material.dart';
import 'package:flutter_application_peliculas202601/providers/movies_provider.dart';
import 'package:flutter_application_peliculas202601/services/services.dart';
import 'package:flutter_application_peliculas202601/widgets/card_swiper.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    //return Container();
    final moviesProvider = Provider.of<MoviesProvider>(context);
    final authProvider = Provider.of<AuthService>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Peliculas en Cines'),

        leading: IconButton(
          icon: Icon(Icons.login_outlined),
          onPressed: () {
            authProvider.logout();
            Navigator.pushReplacementNamed(context, 'login');
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('Logout App')));
          },
        ),
        elevation: 0,
        actions: [IconButton(onPressed: () {}, icon: Icon(Icons.search))],
      ),

      // body: Center(child: Text('Home Screen')),
      // body: Column(
      //   children: [
      //     // Text('Encabezado  - Swiper'),
      //     CardSwiper(),
      //     Text('Detalle'),
      //   ],
      // ),

      // body: SingleChildScrollView(
      //   child: Column(children: [CardSwiper(), Text('Detalle')]),
      // ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            CardSwiper(movies: moviesProvider.onDisplayMovies),
            Text('Detalle'),
            // MovieSlider(),
          ],
        ),
      ),
    );
  }
}
