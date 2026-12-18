import 'package:flutter/material.dart';

import '../data/vocabulary_data.dart';
import '../models/language_option.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/flashcard_widget.dart';

class FlashcardsScreen extends StatefulWidget {
  const FlashcardsScreen({super.key});

  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen> {
  String _selectedCategory = 'All';
  int _currentIndex = 0;
  bool _showAnswer = false;

  void _flipAndTrack(String vocabId) {
    final nextShow = !_showAnswer;
    setState(() {
      _showAnswer = nextShow;
    });
    if (nextShow) {
      AppStateScope.of(context).progress.markFlashcardStudied(vocabId);
    }
  }

  void _goToCard(int index, int maxLength, String currentId) {
    AppStateScope.of(context).tts.stop();
    AppStateScope.of(context).progress.markFlashcardStudied(currentId);
    setState(() {
      _currentIndex = index.clamp(0, maxLength - 1);
      _showAnswer = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final settings = appState.settings.current;
    final learningLang = SupportedLanguages.byCode(settings.learningLanguage);
    final categories = ['All', ...VocabularyCategories.all];

    final cards = appState.vocabulary.filter(
      category: _selectedCategory,
      learningLanguage: settings.learningLanguage,
      knownLanguage: settings.knownLanguage,
    );

    final safeIndex = cards.isEmpty ? 0 : _currentIndex.clamp(0, cards.length - 1);
    final currentCard = cards.isEmpty ? null : cards[safeIndex];
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Flashcards'),
        actions: [
          if (cards.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    'Card ${safeIndex + 1} of ${cards.length}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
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
                  onSelected: (_) {
                    setState(() {
                      _selectedCategory = cat;
                      _currentIndex = 0;
                      _showAnswer = false;
                    });
                  },
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : null,
                    fontWeight: FontWeight.w600,
                  ),
                );
              },
            ),
          ),
          if (currentCard != null) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        '${learningLang.name} Deck Progress',
                        style: theme.textTheme.labelMedium,
                      ),
                      const Spacer(),
                      Text(
                        '${appState.progress.flashcardsStudiedCount} cards studied',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: (safeIndex + 1) / cards.length,
                      minHeight: 8,
                      backgroundColor: AppColors.primaryLight,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
                child: FlashcardWidget(
                  vocabulary: currentCard,
                  learningLanguage: settings.learningLanguage,
                  knownLanguage: settings.knownLanguage,
                  showAnswer: _showAnswer,
                  isLearned: appState.progress.isLearned(currentCard.id),
                  isSpeaking: appState.tts.isSpeaking &&
                      appState.tts.activeItemId == currentCard.id,
                  onFlip: () => _flipAndTrack(currentCard.id),
                  onSpeakWord: () async {
                    final text =
                        currentCard.translationFor(settings.learningLanguage);
                    if (text == null) return;
                    final result = await appState.tts.speak(
                      text: text,
                      languageCode: settings.learningLanguage,
                      speechRate: settings.ttsSpeechRate,
                      itemId: currentCard.id,
                    );
                    if (!result.success && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(result.message ?? 'Voice unavailable.'),
                        ),
                      );
                    }
                  },
                  onSpeakExample: () async {
                    final example =
                        currentCard.exampleFor(settings.learningLanguage);
                    if (example == null) return;
                    final result = await appState.tts.speak(
                      text: example,
                      languageCode: settings.learningLanguage,
                      speechRate: settings.ttsSpeechRate,
                      itemId: '${currentCard.id}_ex',
                    );
                    if (!result.success && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(result.message ?? 'Voice unavailable.'),
                        ),
                      );
                    }
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _flipAndTrack(currentCard.id),
                          icon: Icon(
                            _showAnswer
                                ? Icons.visibility_off_rounded
                                : Icons.visibility_rounded,
                          ),
                          label: Text(_showAnswer ? 'Hide Answer' : 'Show Answer'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () async {
                            await appState.progress.markFlashcardStudied(
                              currentCard.id,
                            );
                            await appState.progress.toggleLearned(
                              currentCard.id,
                            );
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor:
                                appState.progress.isLearned(currentCard.id)
                                    ? AppColors.success
                                    : AppColors.primary,
                          ),
                          icon: Icon(
                            appState.progress.isLearned(currentCard.id)
                                ? Icons.check_circle_rounded
                                : Icons.check_circle_outline_rounded,
                          ),
                          label: Text(
                            appState.progress.isLearned(currentCard.id)
                                ? 'Learned'
                                : 'Mark as Learned',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: safeIndex > 0
                              ? () => _goToCard(
                                    safeIndex - 1,
                                    cards.length,
                                    currentCard.id,
                                  )
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.secondaryLight,
                            foregroundColor: AppColors.secondary,
                          ),
                          icon: const Icon(Icons.arrow_back_rounded),
                          label: const Text('Previous'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: safeIndex < cards.length - 1
                              ? () => _goToCard(
                                    safeIndex + 1,
                                    cards.length,
                                    currentCard.id,
                                  )
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: const Text('Next'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
