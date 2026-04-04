import 'package:flutter/material.dart';
import 'package:flutter_application_peliculas202601/providers/the_simpsons_provider.dart';
import 'package:provider/provider.dart';

class ListviewScreen extends StatelessWidget {
  final options = const [
    'Megaman',
    'Metal Gear',
    'Super Smash',
    'Final Fantasy',
  ];

  const ListviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final characterProvider = Provider.of<TheSimpsonsProvider>(context);
    print(characterProvider.onDisplayCharacter);

    return Scaffold(
      appBar: AppBar(title: const Text('Personajes de los Simpsons')),

      body: ListView.builder(
        itemBuilder: (context, index) {
          final character = characterProvider.onDisplayCharacter[index];
          return ListTile(
            leading: FadeInImage(
              placeholder: const AssetImage('assets/no-image.jpg'),
              image: NetworkImage(
                character.getPortraitUrl(),
                webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
              ),
              width: 40,
              height: 40,
              fit: BoxFit.cover,
            ),
            title: Text(character.name),
            trailing: const Icon(Icons.arrow_forward_ios_outlined),
          );
        },
        itemCount: characterProvider.onDisplayCharacter.length,
      ),

      // body: ListView(
      //   children: [
      //     /*
      //  Text('Dato1'),
      //  Text('Dato2'),
      //  Text('Dato3'),
      //  ListTile(
      //    leading: Icon(Icons.access_alarm),
      //    tileColor: Color(0xFFFF9000),
      //    title: Text('Dato4'),
      //    trailing: Icon(Icons.arrow_forward_ios_outlined),
      //  )
      //  */
      //     ...options.map(
      //       (juego) => ListTile(
      //         leading: Icon(Icons.access_alarm),
      //         tileColor: Color(0xFFFF9000),
      //         title: Text(juego),
      //         trailing: Icon(Icons.arrow_forward_ios_outlined),
      //       ),
      //     ),
      //   ],
      // ),

      /*
    body: const Center(
      child: Text('Listview1Screen')),
    */
    );
  }
}
