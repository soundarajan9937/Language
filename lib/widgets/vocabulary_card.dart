import 'package:flutter/material.dart';

import '../models/language_option.dart';
import '../models/vocabulary.dart';
import '../theme/app_theme.dart';

class VocabularyCard extends StatelessWidget {
  final Vocabulary vocabulary;
  final String learningLanguage;
  final String knownLanguage;
  final bool isLearned;
  final bool isSpeaking;
  final VoidCallback onSpeak;
  final VoidCallback onToggleLearned;
  final VoidCallback onTap;

  const VocabularyCard({
    super.key,
    required this.vocabulary,
    required this.learningLanguage,
    required this.knownLanguage,
    required this.isLearned,
    required this.isSpeaking,
    required this.onSpeak,
    required this.onToggleLearned,
    required this.onTap,
  });

  Color _difficultyColor(String difficulty) {
    switch (difficulty) {
      case 'hard':
        return AppColors.accent;
      case 'medium':
        return AppColors.secondary;
      default:
        return AppColors.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final learningWord = vocabulary.translationFor(learningLanguage);
    final knownWord = vocabulary.translationFor(knownLanguage);
    final learningExample = vocabulary.exampleFor(learningLanguage);
    final knownExample = vocabulary.exampleFor(knownLanguage);
    final learningLang = SupportedLanguages.byCode(learningLanguage);
    final diffColor = _difficultyColor(vocabulary.difficulty);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      vocabulary.category,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: diffColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      vocabulary.difficulty.toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: diffColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: onSpeak,
                    tooltip: 'Pronounce in ${learningLang.name}',
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: Icon(
                        isSpeaking
                            ? Icons.graphic_eq_rounded
                            : Icons.volume_up_rounded,
                        key: ValueKey(isSpeaking),
                        color: isSpeaking ? AppColors.accent : AppColors.secondary,
                      ),
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.secondaryLight,
                    ),
                  ),
                  const SizedBox(width: 6),
                  AnimatedScale(
                    scale: isLearned ? 1.05 : 1.0,
                    duration: const Duration(milliseconds: 200),
                    child: IconButton(
                      onPressed: onToggleLearned,
                      tooltip: isLearned ? 'Marked as Learned' : 'Mark as Learned',
                      icon: Icon(
                        isLearned
                            ? Icons.check_circle_rounded
                            : Icons.check_circle_outline_rounded,
                        color: isLearned
                            ? AppColors.success
                            : AppColors.textSecondary,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: isLearned
                            ? AppColors.successLight
                            : AppColors.background,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                learningWord ?? 'Unavailable in ${learningLang.name}',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                knownWord ?? 'Translation unavailable in local dataset',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: knownWord != null ? AppColors.primary : AppColors.accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (learningExample != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.brightness == Brightness.dark
                        ? AppColors.darkBackground
                        : AppColors.background,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        learningExample,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (knownExample != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          knownExample,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
