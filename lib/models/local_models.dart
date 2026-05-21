class FavoriteWord {
  final int? id;
  final String word;
  final String phonetic;
  final String firstDefinition;
  final String audioUrl;
  final DateTime savedAt;

  FavoriteWord({
    this.id,
    required this.word,
    required this.phonetic,
    required this.firstDefinition,
    required this.audioUrl,
    required this.savedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'word': word,
      'phonetic': phonetic,
      'firstDefinition': firstDefinition,
      'audioUrl': audioUrl,
      'savedAt': savedAt.toIso8601String(),
    };
  }

  factory FavoriteWord.fromMap(Map<String, dynamic> map) {
    return FavoriteWord(
      id: map['id'],
      word: map['word'],
      phonetic: map['phonetic'] ?? '',
      firstDefinition: map['firstDefinition'] ?? '',
      audioUrl: map['audioUrl'] ?? '',
      savedAt: DateTime.parse(map['savedAt']),
    );
  }
}

class SearchHistory {
  final int? id;
  final String word;
  final DateTime searchedAt;

  SearchHistory({
    this.id,
    required this.word,
    required this.searchedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'word': word,
      'searchedAt': searchedAt.toIso8601String(),
    };
  }

  factory SearchHistory.fromMap(Map<String, dynamic> map) {
    return SearchHistory(
      id: map['id'],
      word: map['word'],
      searchedAt: DateTime.parse(map['searchedAt']),
    );
  }
}