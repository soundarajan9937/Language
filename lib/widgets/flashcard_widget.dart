import 'dart:math';

import 'package:flutter/material.dart';

import '../models/language_option.dart';
import '../models/vocabulary.dart';
import '../theme/app_theme.dart';

class FlashcardWidget extends StatelessWidget {
  final Vocabulary vocabulary;
  final String learningLanguage;
  final String knownLanguage;
  final bool showAnswer;
  final bool isLearned;
  final bool isSpeaking;
  final VoidCallback onFlip;
  final VoidCallback onSpeakWord;
  final VoidCallback onSpeakExample;

  const FlashcardWidget({
    super.key,
    required this.vocabulary,
    required this.learningLanguage,
    required this.knownLanguage,
    required this.showAnswer,
    required this.isLearned,
    required this.isSpeaking,
    required this.onFlip,
    required this.onSpeakWord,
    required this.onSpeakExample,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onFlip,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: showAnswer ? pi : 0),
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeInOutCubic,
        builder: (context, angle, child) {
          final isBackVisible = angle >= pi / 2;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateY(angle),
            child: isBackVisible
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(pi),
                    child: _buildBack(context),
                  )
                : _buildFront(context),
          );
        },
      ),
    );
  }

  Widget _buildFront(BuildContext context) {
    final theme = Theme.of(context);
    final learningLang = SupportedLanguages.byCode(learningLanguage);
    final word = vocabulary.translationFor(learningLanguage);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, Color(0xFF5D7CF7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              _PillBadge(
                label: '${learningLang.name} • ${vocabulary.category}',
                background: Colors.white.withValues(alpha: 0.2),
                foreground: Colors.white,
              ),
              const Spacer(),
              if (isLearned)
                const _PillBadge(
                  label: 'Learned',
                  background: AppColors.success,
                  foreground: Colors.white,
                ),
            ],
          ),
          Column(
            children: [
              Text(
                word ?? 'Not available in ${learningLang.name}',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: onSpeakWord,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.22),
                  foregroundColor: Colors.white,
                ),
                icon: Icon(
                  isSpeaking ? Icons.graphic_eq_rounded : Icons.volume_up_rounded,
                ),
                label: Text(isSpeaking ? 'Speaking...' : 'Listen'),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.touch_app_rounded,
                size: 18,
                color: Colors.white.withValues(alpha: 0.85),
              ),
              const SizedBox(width: 6),
              Text(
                'Tap card or press Show Answer',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBack(BuildContext context) {
    final theme = Theme.of(context);
    final knownLang = SupportedLanguages.byCode(knownLanguage);
    final learningLang = SupportedLanguages.byCode(learningLanguage);
    final word = vocabulary.translationFor(learningLanguage);
    final translation = vocabulary.translationFor(knownLanguage);
    final exampleLearning = vocabulary.exampleFor(learningLanguage);
    final exampleKnown = vocabulary.exampleFor(knownLanguage);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFFFFF), Color(0xFFF3F0FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.secondary.withValues(alpha: 0.2),
            blurRadius: 22,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              _PillBadge(
                label: '${knownLang.name} Meaning',
                background: AppColors.secondaryLight,
                foreground: AppColors.secondary,
              ),
              const Spacer(),
              IconButton(
                onPressed: onSpeakWord,
                tooltip: 'Pronounce ${learningLang.name} word',
                icon: const Icon(Icons.volume_up_rounded),
                color: AppColors.primary,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.primaryLight,
                ),
              ),
            ],
          ),
          Column(
            children: [
              Text(
                translation ?? 'Unavailable in local dataset',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: AppColors.textPrimary,
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (word != null) ...[
                const SizedBox(height: 6),
                Text(
                  word,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ],
              if (exampleLearning != null) ...[
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Example',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.secondary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          InkWell(
                            onTap: onSpeakExample,
                            borderRadius: BorderRadius.circular(12),
                            child: const Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(
                                Icons.record_voice_over_rounded,
                                size: 18,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        exampleLearning,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (exampleKnown != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          exampleKnown,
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
          Text(
            'Tap card to flip back',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PillBadge extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;

  const _PillBadge({
    required this.label,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
