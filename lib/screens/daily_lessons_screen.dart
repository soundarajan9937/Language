import 'package:flutter/material.dart';

import '../models/language_option.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/vocabulary_card.dart';
import 'vocabulary_detail_screen.dart';

class DailyLessonsScreen extends StatelessWidget {
  final VoidCallback? onOpenFlashcards;
  final VoidCallback? onOpenQuiz;

  const DailyLessonsScreen({
    super.key,
    this.onOpenFlashcards,
    this.onOpenQuiz,
  });

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final settings = appState.settings.current;
    final learnedIds = appState.progress.learnedVocabularyIds;
    final lessonWords = appState.vocabulary.buildDailyLesson(
      dailyGoal: settings.dailyGoal,
      learnedIds: learnedIds,
      learningLanguage: settings.learningLanguage,
      knownLanguage: settings.knownLanguage,
    );
    final learningLang = SupportedLanguages.byCode(settings.learningLanguage);
    final learnedInLesson =
        lessonWords.where((w) => learnedIds.contains(w.id)).length;
    final progressRatio =
        lessonWords.isEmpty ? 0.0 : learnedInLesson / lessonWords.length;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Lesson'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.secondary, AppColors.primary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(26),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        color: AppColors.highlight,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Today\'s ${learningLang.name} Lesson',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Goal: ${settings.dailyGoal} words • $learnedInLesson/${lessonWords.length} completed',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progressRatio.clamp(0.0, 1.0),
                    minHeight: 10,
                    backgroundColor: Colors.white.withValues(alpha: 0.22),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.highlight,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    if (onOpenFlashcards != null)
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop();
                            onOpenFlashcards?.call();
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.primary,
                          ),
                          icon: const Icon(Icons.style_rounded, size: 18),
                          label: const Text('Flashcards'),
                        ),
                      ),
                    if (onOpenFlashcards != null && onOpenQuiz != null)
                      const SizedBox(width: 10),
                    if (onOpenQuiz != null)
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop();
                            onOpenQuiz?.call();
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.quiz_rounded, size: 18),
                          label: const Text('Take Quiz'),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Lesson Words (${lessonWords.length})',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          ...lessonWords.map((vocab) {
            final isLearned = appState.progress.isLearned(vocab.id);
            final isSpeaking =
                appState.tts.isSpeaking && appState.tts.activeItemId == vocab.id;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: VocabularyCard(
                vocabulary: vocab,
                learningLanguage: settings.learningLanguage,
                knownLanguage: settings.knownLanguage,
                isLearned: isLearned,
                isSpeaking: isSpeaking,
                onSpeak: () async {
                  final text = vocab.translationFor(settings.learningLanguage);
                  if (text == null) return;
                  final result = await appState.tts.speak(
                    text: text,
                    languageCode: settings.learningLanguage,
                    speechRate: settings.ttsSpeechRate,
                    itemId: vocab.id,
                  );
                  if (!result.success && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(result.message ?? 'Voice unavailable.'),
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
                      builder: (_) => VocabularyDetailScreen(vocabulary: vocab),
                    ),
                  );
                },
              ),
            );
          }),
        ],
      ),
    );
  }
}
