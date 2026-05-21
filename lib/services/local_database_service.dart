import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/local_models.dart';
import '../models/word_model.dart';

class LocalDatabaseService {
  static Database? _database;
  static final LocalDatabaseService instance = LocalDatabaseService._();

  LocalDatabaseService._();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'rikz_dictionary.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE favorites (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            word TEXT UNIQUE NOT NULL,
            phonetic TEXT,
            firstDefinition TEXT,
            audioUrl TEXT,
            savedAt TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE search_history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            word TEXT NOT NULL,
            searchedAt TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE offline_words (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            word TEXT UNIQUE NOT NULL,
            phonetic TEXT,
            audioUrl TEXT,
            fullData TEXT NOT NULL,
            savedAt TEXT NOT NULL
          )
        ''');

        await db.execute('CREATE INDEX idx_word ON offline_words(word)');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS offline_words (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              word TEXT UNIQUE NOT NULL,
              phonetic TEXT,
              audioUrl TEXT,
              fullData TEXT NOT NULL,
              savedAt TEXT NOT NULL
            )
          ''');
          await db.execute('CREATE INDEX IF NOT EXISTS idx_word ON offline_words(word)');
        }
      },
    );
  }

  Future<int> addFavorite(FavoriteWord favorite) async {
    final db = await database;
    try {
      return await db.insert(
        'favorites',
        favorite.toMap()..remove('id'),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      return -1;
    }
  }

  Future<List<FavoriteWord>> getFavorites() async {
    final db = await database;
    final maps = await db.query(
      'favorites',
      orderBy: 'savedAt DESC',
    );
    return maps.map((map) => FavoriteWord.fromMap(map)).toList();
  }

  Future<bool> isFavorite(String word) async {
    final db = await database;
    final result = await db.query(
      'favorites',
      where: 'word = ?',
      whereArgs: [word.toLowerCase()],
    );
    return result.isNotEmpty;
  }

  Future<int> removeFavorite(String word) async {
    final db = await database;
    return await db.delete(
      'favorites',
      where: 'word = ?',
      whereArgs: [word.toLowerCase()],
    );
  }

  Future<int> addSearchHistory(SearchHistory history) async {
    final db = await database;
    await db.delete(
      'search_history',
      where: 'word = ?',
      whereArgs: [history.word.toLowerCase()],
    );
    return await db.insert(
      'search_history',
      history.toMap()..remove('id'),
    );
  }

  Future<List<SearchHistory>> getSearchHistory() async {
    final db = await database;
    final maps = await db.query(
      'search_history',
      orderBy: 'searchedAt DESC',
      limit: 50,
    );
    return maps.map((map) => SearchHistory.fromMap(map)).toList();
  }

  Future<int> clearSearchHistory() async {
    final db = await database;
    return await db.delete('search_history');
  }

  Future<int> clearAllData() async {
    final db = await database;
    await db.delete('favorites');
    await db.delete('search_history');
    return 1;
  }

  Future<int> saveOfflineWord(Word word) async {
    final db = await database;

    return await db.insert(
      'offline_words',
      {
        'word': word.word.toLowerCase(),
        'phonetic': word.phonetic,
        'audioUrl': word.audioUrl,
        'fullData': jsonEncode(word.toJson()),
        'savedAt': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Word?> getOfflineWord(String word) async {
    final db = await database;
    final result = await db.query(
      'offline_words',
      where: 'word = ?',
      whereArgs: [word.toLowerCase()],
    );
    if (result.isEmpty) return null;
    final data = jsonDecode(result.first['fullData'] as String);
    return Word.fromJson(data);
  }

  Future<List<String>> searchOfflineWords(String prefix) async {
    final db = await database;
    final result = await db.query(
      'offline_words',
      columns: ['word'],
      where: 'word LIKE ?',
      whereArgs: ['${prefix.toLowerCase()}%'],
      limit: 20,
    );
    return result.map((r) => r['word'] as String).toList();
  }

  Future<bool> hasOfflineWord(String word) async {
    final db = await database;
    final result = await db.query(
      'offline_words',
      where: 'word = ?',
      whereArgs: [word.toLowerCase()],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  Future<int> deleteOfflineWord(String word) async {
    final db = await database;
    return await db.delete(
      'offline_words',
      where: 'word = ?',
      whereArgs: [word.toLowerCase()],
    );
  }

  Future<List<String>> getAllOfflineWords() async {
    final db = await database;
    final result = await db.query(
      'offline_words',
      columns: ['word'],
      orderBy: 'savedAt DESC',
    );
    return result.map((r) => r['word'] as String).toList();
  }
}