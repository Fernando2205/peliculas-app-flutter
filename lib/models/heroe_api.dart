class HeroeApi {
  HeroeApi({
    required this.id,
    required this.nombre,
    required this.bio,
    required this.img,
    required this.aparicion,
    required this.casa,
  });

  final String id;
  final String nombre;
  final String bio;
  final String img;
  final String aparicion;
  final String casa;

  static String _readString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null) return '';
    return value.toString().trim();
  }

  factory HeroeApi.fromMap(Map<String, dynamic> json) {
    return HeroeApi(
      id: _readString(json, 'id'),
      nombre: _readString(json, 'nombre'),
      bio: _readString(json, 'bio'),
      img: _readString(json, 'img'),
      aparicion: _readString(json, 'aparicion'),
      casa: _readString(json, 'casa'),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'bio': bio,
      'img': img,
      'aparicion': aparicion,
      'casa': casa,
    };
  }

  HeroeApi copyWith({
    String? id,
    String? nombre,
    String? bio,
    String? img,
    String? aparicion,
    String? casa,
  }) {
    return HeroeApi(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      bio: bio ?? this.bio,
      img: img ?? this.img,
      aparicion: aparicion ?? this.aparicion,
      casa: casa ?? this.casa,
    );
  }
}
