import 'dart:convert';

class TheSimpsonsResponse {
  int count;
  String? next;
  String? prev;
  List<Character> results;

  TheSimpsonsResponse({
    required this.count,
    this.next,
    this.prev,
    required this.results,
  });

  factory TheSimpsonsResponse.fromJson(String str) =>
      TheSimpsonsResponse.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory TheSimpsonsResponse.fromMap(Map<String, dynamic> json) =>
      TheSimpsonsResponse(
        count: json["count"],
        next: json["next"],
        prev: json["prev"],
        results: List<Character>.from(
          json["results"].map((c) => Character.fromMap(c)),
        ),
      );
  Map<String, dynamic> toMap() => {
    'count': count,
    'next': next,
    'prev': prev,
    'results': List<dynamic>.from(results.map((c) => c.toMap())),
  };
}

class Character {
  int id;
  int age;
  Birthday birthday;
  Gender gender;
  String name;
  Occupation occupation;
  String? portraitPath;
  List<String> phrases;
  Status status;

  static const String _cdnBaseUrl = 'https://cdn.thesimpsonsapi.com';

  /// Tamaños disponibles: 200, 500, 1280
  String getPortraitUrl({int size = 500}) {
    if (portraitPath == null) return '';
    return '$_cdnBaseUrl/$size$portraitPath';
  }

  Character({
    required this.id,
    required this.age,
    required this.birthday,
    required this.gender,
    required this.name,
    required this.occupation,
    this.portraitPath,
    required this.phrases,
    required this.status,
  });
  factory Character.fromJson(String str) => Character.fromMap(json.decode(str));
  String toJson() => json.encode(toMap());

  factory Character.fromMap(Map<String, dynamic> json) => Character(
    id: json["id"],
    age: json["age"] ?? 0,
    birthday: Birthday(birthday: json["birthdate"]),
    gender: genderValues.map[json["gender"]] ?? Gender.unknown,
    name: json["name"] ?? '',
    occupation: Occupation(occupation: json["occupation"] ?? ''),
    portraitPath: json["portrait_path"],
    phrases: List<String>.from((json["phrases"] ?? []).map((x) => x)),
    status: statusValues.map[json["status"]] ?? Status.unknown,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'age': age,
    'birthday': birthday.birthday,
    'gender': genderValues.reverse[gender],
    'name': name,
    'occupation': occupation.toMap(),
    'portrait_path': portraitPath,
    'phrases': List<dynamic>.from(phrases.map((x) => x)),
    'status': statusValues.reverse[status],
  };
}

enum Gender { male, female, unknown }

final genderValues = EnumValues({
  'Male': Gender.male,
  'Female': Gender.female,
  'Unknown': Gender.unknown,
});

enum Status { alive, deceased, unknown }

final statusValues = EnumValues({
  'Alive': Status.alive,
  'Deceased': Status.deceased,
  'Unknown': Status.unknown,
});

class Occupation {
  String occupation;

  Occupation({required this.occupation});

  factory Occupation.fromMap(Map<String, dynamic> json) =>
      Occupation(occupation: json["occupation"]);

  Map<String, dynamic> toMap() => {'occupation': occupation};
}

class EnumValues<T> {
  Map<String, T> map;
  late Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    reverseMap = map.map((k, v) => MapEntry(v, k));
    return reverseMap;
  }
}

class Birthday {
  String? birthday;
  Birthday({this.birthday});
}
