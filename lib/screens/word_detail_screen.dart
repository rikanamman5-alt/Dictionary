import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class WordDetailScreen extends StatelessWidget {
  final String word;
  final String phonetic;
  final String audioUrl;

  const WordDetailScreen({
    super.key,
    required this.word,
    this.phonetic = '',
    this.audioUrl = '',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: AppTheme.primaryColor,
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: true,
              title: Text(word, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppTheme.primaryColor, AppTheme.primaryDark],
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.share),
                onPressed: () {},
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (phonetic.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: AppTheme.cardShadow, blurRadius: 8)],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.record_voice_over, color: AppTheme.primaryColor),
                          const SizedBox(width: 12),
                          Text(phonetic, style: AppTextStyles.phonetic),
                        ],
                      ),
                    ),
                  const SizedBox(height: 24),
                  const Text('Loading...', style: TextStyle(color: AppTheme.textSecondary)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}