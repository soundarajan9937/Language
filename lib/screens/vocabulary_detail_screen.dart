import 'package:flutter/material.dart';

import '../models/language_option.dart';
import '../models/vocabulary.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';

class VocabularyDetailScreen extends StatelessWidget {
  final Vocabulary vocabulary;

  const VocabularyDetailScreen({super.key, required this.vocabulary});

  Future<void> _speak(
    BuildContext context, {
    required String text,
    required String languageCode,
    required String itemId,
  }) async {
    final appState = AppStateScope.of(context);
    final result = await appState.tts.speak(
      text: text,
      languageCode: languageCode,
      speechRate: appState.settings.current.ttsSpeechRate,
      itemId: itemId,
    );
    if (!result.success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message ?? 'Voice unavailable.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final settings = appState.settings.current;
    final learningLang = SupportedLanguages.byCode(settings.learningLanguage);
    final knownLang = SupportedLanguages.byCode(settings.knownLanguage);
    final isLearned = appState.progress.isLearned(vocabulary.id);
    final isSpeakingWord =
        appState.tts.isSpeaking && appState.tts.activeItemId == '${vocabulary.id}_word';
    final isSpeakingExample =
        appState.tts.isSpeaking && appState.tts.activeItemId == '${vocabulary.id}_ex';

    final learningWord = vocabulary.translationFor(settings.learningLanguage);
    final knownWord = vocabulary.translationFor(settings.knownLanguage);
    final learningExample = vocabulary.exampleFor(settings.learningLanguage);
    final knownExample = vocabulary.exampleFor(settings.knownLanguage);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Word Details'),
        actions: [
          if (appState.tts.isSpeaking)
            IconButton(
              onPressed: appState.tts.stop,
              tooltip: 'Stop audio',
              icon: const Icon(Icons.stop_circle_outlined),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.secondary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _TagChip(
                      label: vocabulary.category,
                      background: Colors.white.withValues(alpha: 0.2),
                      foreground: Colors.white,
                    ),
                    const SizedBox(width: 8),
                    _TagChip(
                      label: vocabulary.difficulty.toUpperCase(),
                      background: AppColors.highlight,
                      foreground: AppColors.textPrimary,
                    ),
                    const Spacer(),
                    Text(
                      learningLang.name,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  learningWord ?? 'Unavailable in ${learningLang.name}',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  knownWord != null
                      ? '${knownLang.name}: $knownWord'
                      : 'Translation unavailable in local dataset',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.92),
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      onPressed: learningWord == null
                          ? null
                          : () => _speak(
                                context,
                                text: learningWord,
                                languageCode: settings.learningLanguage,
                                itemId: '${vocabulary.id}_word',
                              ),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                      ),
                      icon: Icon(
                        isSpeakingWord
                            ? Icons.graphic_eq_rounded
                            : Icons.volume_up_rounded,
                      ),
                      label: Text(isSpeakingWord ? 'Speaking...' : 'Pronounce Word'),
                    ),
                    FilledButton.icon(
                      onPressed: () async {
                        await appState.progress.toggleLearned(vocabulary.id);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: isLearned
                            ? AppColors.success
                            : Colors.white.withValues(alpha: 0.22),
                        foregroundColor: Colors.white,
                      ),
                      icon: Icon(
                        isLearned
                            ? Icons.check_circle_rounded
                            : Icons.check_circle_outline_rounded,
                      ),
                      label: Text(isLearned ? 'Learned' : 'Mark as Learned'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.secondaryLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.format_quote_rounded,
                          color: AppColors.secondary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Example Sentence',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      if (learningExample != null)
                        IconButton(
                          onPressed: () => _speak(
                            context,
                            text: learningExample,
                            languageCode: settings.learningLanguage,
                            itemId: '${vocabulary.id}_ex',
                          ),
                          tooltip: 'Pronounce example',
                          icon: Icon(
                            isSpeakingExample
                                ? Icons.graphic_eq_rounded
                                : Icons.record_voice_over_rounded,
                            color: AppColors.primary,
                          ),
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.primaryLight,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    learningExample ??
                        'No example sentence available in ${learningLang.name}.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    knownExample ??
                        'Translation of example sentence is not available.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'All Supported Translations',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Available entries in the offline dataset',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  ...SupportedLanguages.all.map((lang) {
                    final word = vocabulary.translationFor(lang.code);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: lang.color.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              lang.shortCode,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: lang.color,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  lang.name,
                                  style: theme.textTheme.labelMedium,
                                ),
                                Text(
                                  word ?? 'Unavailable',
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: word == null
                                        ? AppColors.textSecondary
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (word != null)
                            IconButton(
                              onPressed: () => _speak(
                                context,
                                text: word,
                                languageCode: lang.code,
                                itemId: '${vocabulary.id}_${lang.code}',
                              ),
                              icon: const Icon(Icons.volume_up_rounded),
                              color: lang.color,
                            ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Note: Spoken pronunciation uses your device\'s installed Text-to-Speech voices, so availability varies by device.',
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;

  const _TagChip({
    required this.label,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
