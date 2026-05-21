import 'package:flutter/material.dart';
import '../services/audio_service.dart';
import '../services/dictionary_api_service.dart';
import '../services/local_database_service.dart';
import '../models/local_models.dart';
import '../models/word_model.dart';
import '../theme/app_theme.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/word_card.dart';
import '../widgets/common_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  Word? _currentWord;
  List<String> _suggestions = [];
  List<String> _relatedWords = [];
  bool _isLoading = false;
  bool _isFavorite = false;
  Set<String> _favoriteWords = {};

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final favorites = await LocalDatabaseService.instance.getFavorites();
    setState(() {
      _favoriteWords = favorites.map((f) => f.word.toLowerCase()).toSet();
    });
  }

  Future<void> _searchWord(String query) async {
    if (query.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _suggestions = [];
    });

    final word = await DictionaryApiService.instance.getWordDefinition(query);
    final related = await DictionaryApiService.instance.getRelatedWords(query);
    final isFav = await LocalDatabaseService.instance.isFavorite(query.toLowerCase());

    await LocalDatabaseService.instance.addSearchHistory(
      SearchHistory(word: query, searchedAt: DateTime.now()),
    );

    setState(() {
      _currentWord = word;
      _relatedWords = related;
      _isLoading = false;
      _isFavorite = isFav;
    });
  }

  Future<void> _toggleFavorite() async {
    if (_currentWord == null) return;

    if (_isFavorite) {
      await LocalDatabaseService.instance.removeFavorite(_currentWord!.word.toLowerCase());
    } else {
      final firstDef = _currentWord!.meanings.isNotEmpty &&
              _currentWord!.meanings.first.definitions.isNotEmpty
          ? _currentWord!.meanings.first.definitions.first.definition
          : '';
      await LocalDatabaseService.instance.addFavorite(
        FavoriteWord(
          word: _currentWord!.word,
          phonetic: _currentWord!.phonetic,
          firstDefinition: firstDef,
          audioUrl: _currentWord!.audioUrl,
          savedAt: DateTime.now(),
        ),
      );
    }

    setState(() {
      _isFavorite = !_isFavorite;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor,
                boxShadow: [BoxShadow(color: AppTheme.cardShadow, blurRadius: 10, offset: const Offset(0, 4))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(51),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.auto_stories, color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Rikz-Dictionary', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                            Text('Offline English Dictionary', style: TextStyle(color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.favorite, color: Colors.white),
                        onPressed: () {},
                      ),
                      IconButton(
                        icon: const Icon(Icons.history, color: Colors.white),
                        onPressed: () {},
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SearchBarWidget(onSearch: _searchWord, isLoading: _isLoading),
                ],
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const LoadingWidget(message: 'Searching...')
                  : _currentWord != null
                      ? _buildResult()
                      : _buildEmptyState(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResult() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        WordCard(
          word: _currentWord!,
          isFavorite: _isFavorite,
          onFavorite: _toggleFavorite,
          onPlayAudio: () {
            if (_currentWord!.audioUrl.isNotEmpty) {
              AudioService.instance.playFromUrl(_currentWord!.audioUrl);
            }
          },
        ),
        if (_relatedWords.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Text('Related Words', style: AppTextStyles.titleLarge),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _relatedWords.map((w) {
              return ActionChip(
                label: Text(w),
                backgroundColor: AppTheme.primaryColor.withAlpha(25),
                labelStyle: AppTextStyles.chipText,
                onPressed: () => _searchWord(w),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildEmptyState() {
    return EmptyStateWidget(
      icon: Icons.search,
      title: 'Search for any word',
      subtitle: 'Enter a word to find its definition, pronunciation, and more.',
    );
  }
}