import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/word_model.dart';
import 'local_database_service.dart';

class OfflineDictionaryService {
  static final OfflineDictionaryService instance = OfflineDictionaryService._();
  OfflineDictionaryService._();

  Future<Word?> getWordOffline(String word) async {
    return await LocalDatabaseService.instance.getOfflineWord(word);
  }

  Future<List<String>> searchOffline(String prefix) async {
    return await LocalDatabaseService.instance.searchOfflineWords(prefix);
  }

  Future<bool> hasOfflineWord(String word) async {
    return await LocalDatabaseService.instance.hasOfflineWord(word);
  }

  Future<void> saveWordOffline(Word word) async {
    await LocalDatabaseService.instance.saveOfflineWord(word);
  }

  Future<List<String>> getAllOfflineWords() async {
    return await LocalDatabaseService.instance.getAllOfflineWords();
  }
}

class DictionaryApiService {
  static const String _baseUrl = 'https://api.dictionaryapi.dev/api/v2/entries/en';
  static const String _datamuseUrl = 'https://api.datamuse.com/words';

  static final DictionaryApiService instance = DictionaryApiService._();
  DictionaryApiService._();

  final Map<String, Word> _cache = {};

  Future<Word?> getWordDefinition(String word) async {
    final normalizedWord = word.toLowerCase().trim();
    if (normalizedWord.isEmpty) return null;

    if (_cache.containsKey(normalizedWord)) {
      return _cache[normalizedWord];
    }

    Word? wordObj = await OfflineDictionaryService.instance.getWordOffline(normalizedWord);
    if (wordObj != null) {
      _cache[normalizedWord] = wordObj;
      return wordObj;
    }

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/$normalizedWord'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List && data.isNotEmpty) {
          final wordData = data[0];
          wordObj = Word.fromJson(wordData);
          _cache[normalizedWord] = wordObj;
          await OfflineDictionaryService.instance.saveWordOffline(wordObj!);
          return wordObj;
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<List<String>> getRelatedWords(String word) async {
    try {
      final response = await http.get(
        Uri.parse('$_datamuseUrl?ml=$word&max=10'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List) {
          return data
              .take(10)
              .map((item) => item['word'].toString())
              .toList();
        }
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<List<String>> getSynonyms(String word) async {
    try {
      final response = await http.get(
        Uri.parse('$_datamuseUrl?rel_syn=$word&max=10'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List) {
          return data
              .take(10)
              .map((item) => item['word'].toString())
              .toList();
        }
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<List<String>> getRhymes(String word) async {
    try {
      final response = await http.get(
        Uri.parse('$_datamuseUrl?rel_rhy=$word&max=10'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List) {
          return data
              .take(10)
              .map((item) => item['word'].toString())
              .toList();
        }
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<List<String>> getSuggestions(String prefix) async {
    if (prefix.length < 2) return [];

    final offlineSuggestions = await OfflineDictionaryService.instance.searchOffline(prefix);
    if (offlineSuggestions.isNotEmpty) {
      return offlineSuggestions;
    }

    try {
      final response = await http.get(
        Uri.parse('$_datamuseUrl?sp=$prefix*&max=5'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List) {
          return data
              .take(5)
              .map((item) => item['word'].toString())
              .toList();
        }
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  void clearCache() {
    _cache.clear();
  }
}