import 'package:flutter/widgets.dart';
import 'package:flutter_application_peliculas202601/models/the_simpsons_response.dart';
import 'package:http/http.dart' as http;

class TheSimpsonsProvider extends ChangeNotifier {
  final String _baseUrl = "thesimpsonsapi.com";
  List<Character> onDisplayCharacter = [];
  TheSimpsonsProvider() {
    print('TheSimpsonsProvider inicializado');
    getOnDisplayCharacters();
  }
  getOnDisplayCharacters() async {
    print('Obteniendo personajes');

    var url = Uri.https(_baseUrl, "/api/characters", {"page": "1"});
    final response = await http.get(url);

    final theSimpsonsResponse = TheSimpsonsResponse.fromJson(response.body);

    onDisplayCharacter = theSimpsonsResponse.results;
    notifyListeners();
  }
}
