import 'package:flutter/material.dart';

import '../data/vocabulary_data.dart';
import '../models/language_option.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/vocabulary_card.dart';
import 'vocabulary_detail_screen.dart';

class VocabularyScreen extends StatefulWidget {
  final String? initialCategory;

  const VocabularyScreen({super.key, this.initialCategory});

  @override
  State<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends State<VocabularyScreen> {
  final TextEditingController _searchController = TextEditingController();
  late String _selectedCategory;
  String _selectedDifficulty = 'all';
  String _query = '';

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory ?? 'All';
  }

  @override
  void didUpdateWidget(covariant VocabularyScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCategory != null &&
        widget.initialCategory != oldWidget.initialCategory) {
      setState(() {
        _selectedCategory = widget.initialCategory!;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final settings = appState.settings.current;
    final learningLang = SupportedLanguages.byCode(settings.learningLanguage);
    final knownLang = SupportedLanguages.byCode(settings.knownLanguage);
    final categories = ['All', ...VocabularyCategories.all];

    final filtered = appState.vocabulary.filter(
      category: _selectedCategory,
      difficulty: _selectedDifficulty,
      query: _query,
      learningLanguage: settings.learningLanguage,
      knownLanguage: settings.knownLanguage,
    );

    final learnedInFilter = filtered
        .where((item) => appState.progress.isLearned(item.id))
        .length;
    final progressRatio =
        filtered.isEmpty ? 0.0 : learnedInFilter / filtered.length;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vocabulary'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Chip(
              avatar: const Icon(
                Icons.translate_rounded,
                size: 16,
                color: AppColors.primary,
              ),
              label: Text('${learningLang.shortCode} → ${knownLang.shortCode}'),
              backgroundColor: AppColors.primaryLight,
              side: BorderSide.none,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText:
                    'Search ${learningLang.name} or ${knownLang.name} words...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = categories[index];
                final isSelected = cat == _selectedCategory;
                return ChoiceChip(
                  label: Text(cat),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : null,
                    fontWeight: FontWeight.w600,
                  ),
                  side: BorderSide(
                    color: isSelected ? AppColors.primary : AppColors.border,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: ['all', 'easy', 'medium', 'hard'].map((diff) {
                final selected = _selectedDifficulty == diff;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(
                      diff == 'all'
                          ? 'All Levels'
                          : diff[0].toUpperCase() + diff.substring(1),
                    ),
                    selected: selected,
                    onSelected: (_) =>
                        setState(() => _selectedDifficulty = diff),
                    selectedColor: AppColors.secondaryLight,
                    checkmarkColor: AppColors.secondary,
                    visualDensity: VisualDensity.compact,
                  ),
                );
              }).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text(
                          'Showing ${filtered.length} words',
                          style: theme.textTheme.labelLarge,
                        ),
                        const Spacer(),
                        Text(
                          '$learnedInFilter learned',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: AppColors.success,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progressRatio.clamp(0.0, 1.0),
                        minHeight: 7,
                        backgroundColor: AppColors.successLight,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.success,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.search_off_rounded,
                            size: 56,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No matching words found',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Try another search term or clear your filters.',
                            style: theme.textTheme.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final vocab = filtered[index];
                      final isLearned = appState.progress.isLearned(vocab.id);
                      final isSpeaking = appState.tts.isSpeaking &&
                          appState.tts.activeItemId == vocab.id;

                      return VocabularyCard(
                        vocabulary: vocab,
                        learningLanguage: settings.learningLanguage,
                        knownLanguage: settings.knownLanguage,
                        isLearned: isLearned,
                        isSpeaking: isSpeaking,
                        onSpeak: () async {
                          final word =
                              vocab.translationFor(settings.learningLanguage);
                          if (word == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'No word available to pronounce in this language.',
                                ),
                              ),
                            );
                            return;
                          }
                          final result = await appState.tts.speak(
                            text: word,
                            languageCode: settings.learningLanguage,
                            speechRate: settings.ttsSpeechRate,
                            itemId: vocab.id,
                          );
                          if (!result.success && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  result.message ?? 'Voice unavailable.',
                                ),
                              ),
                            );
                          }
                        },
                        onToggleLearned: () {
                          appState.progress.toggleLearned(vocab.id);
                        },
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  VocabularyDetailScreen(vocabulary: vocab),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
