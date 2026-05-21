class Word {
  final String word;
  final String phonetic;
  final String audioUrl;
  final List<Meaning> meanings;
  final DateTime? searchedAt;
  final bool isFavorite;

  Word({
    required this.word,
    this.phonetic = '',
    this.audioUrl = '',
    this.meanings = const [],
    this.searchedAt,
    this.isFavorite = false,
  });

  factory Word.fromJson(Map<String, dynamic> json) {
    String phoneticText = '';
    String audioUrl = '';

    if (json['phonetic'] != null) {
      phoneticText = json['phonetic'];
    }

    if (json['phonetics'] != null) {
      final phonetics = json['phonetics'] as List;
      for (var p in phonetics) {
        if (p['audio'] != null && p['audio'].toString().isNotEmpty) {
          audioUrl = p['audio'];
          break;
        }
      }
    }

    final meaningsList = <Meaning>[];
    if (json['meanings'] != null) {
      for (var m in json['meanings']) {
        meaningsList.add(Meaning.fromJson(m));
      }
    }

    return Word(
      word: json['word'] ?? '',
      phonetic: phoneticText,
      audioUrl: audioUrl,
      meanings: meaningsList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'word': word,
      'phonetic': phonetic,
      'audioUrl': audioUrl,
      'meanings': meanings.map((m) => m.toJson()).toList(),
      'searchedAt': searchedAt?.toIso8601String(),
      'isFavorite': isFavorite,
    };
  }

  Word copyWith({
    String? word,
    String? phonetic,
    String? audioUrl,
    List<Meaning>? meanings,
    DateTime? searchedAt,
    bool? isFavorite,
  }) {
    return Word(
      word: word ?? this.word,
      phonetic: phonetic ?? this.phonetic,
      audioUrl: audioUrl ?? this.audioUrl,
      meanings: meanings ?? this.meanings,
      searchedAt: searchedAt ?? this.searchedAt,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}

class Meaning {
  final String partOfSpeech;
  final List<Definition> definitions;
  final List<String> synonyms;
  final List<String> antonyms;

  Meaning({
    required this.partOfSpeech,
    this.definitions = const [],
    this.synonyms = const [],
    this.antonyms = const [],
  });

  factory Meaning.fromJson(Map<String, dynamic> json) {
    final definitionsList = <Definition>[];
    if (json['definitions'] != null) {
      for (var d in json['definitions']) {
        definitionsList.add(Definition.fromJson(d));
      }
    }

    final synonymsList = <String>[];
    if (json['synonyms'] != null) {
      for (var s in json['synonyms']) {
        synonymsList.add(s.toString());
      }
    }

    final antonymsList = <String>[];
    if (json['antonyms'] != null) {
      for (var a in json['antonyms']) {
        antonymsList.add(a.toString());
      }
    }

    return Meaning(
      partOfSpeech: json['partOfSpeech'] ?? '',
      definitions: definitionsList,
      synonyms: synonymsList,
      antonyms: antonymsList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'partOfSpeech': partOfSpeech,
      'definitions': definitions.map((d) => d.toJson()).toList(),
      'synonyms': synonyms,
      'antonyms': antonyms,
    };
  }
}

class Definition {
  final String definition;
  final String example;
  final List<String> synonyms;
  final List<String> antonyms;

  Definition({
    required this.definition,
    this.example = '',
    this.synonyms = const [],
    this.antonyms = const [],
  });

  factory Definition.fromJson(Map<String, dynamic> json) {
    final synonymsList = <String>[];
    if (json['synonyms'] != null) {
      for (var s in json['synonyms']) {
        synonymsList.add(s.toString());
      }
    }

    final antonymsList = <String>[];
    if (json['antonyms'] != null) {
      for (var a in json['antonyms']) {
        antonymsList.add(a.toString());
      }
    }

    return Definition(
      definition: json['definition'] ?? '',
      example: json['example'] ?? '',
      synonyms: synonymsList,
      antonyms: antonymsList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'definition': definition,
      'example': example,
      'synonyms': synonyms,
      'antonyms': antonyms,
    };
  }
}