import 'package:flutter/material.dart';

import '../models/language_option.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import 'daily_lessons_screen.dart';
import 'language_selection_screen.dart';
import 'progress_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  final VoidCallback onOpenFlashcards;
  final VoidCallback onOpenQuiz;

  const ProfileScreen({
    super.key,
    required this.onOpenFlashcards,
    required this.onOpenQuiz,
  });

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final settings = appState.settings.current;
    final learningLang = SupportedLanguages.byCode(settings.learningLanguage);
    final knownLang = SupportedLanguages.byCode(settings.knownLanguage);
    final learned = appState.progress.learnedWordsCount;
    final flashcards = appState.progress.flashcardsStudiedCount;
    final quizzes = appState.progress.quizzesCompletedCount;
    final streak = appState.progress.currentStreakDays;
    final theme = Theme.of(context);

    final rank = learned >= 60
        ? 'Polyglot Champion'
        : learned >= 25
            ? 'Dedicated Scholar'
            : learned >= 5
                ? 'Rising Explorer'
                : 'Curious Beginner';

    final achievements = [
      (
        'First Step',
        'Learn 1 word',
        learned >= 1,
        Icons.looks_one_rounded,
        AppColors.success,
      ),
      (
        'Word Collector',
        'Learn 10 words',
        learned >= 10,
        Icons.auto_awesome_rounded,
        AppColors.primary,
      ),
      (
        'Card Flipper',
        'Study 10 flashcards',
        flashcards >= 10,
        Icons.style_rounded,
        AppColors.secondary,
      ),
      (
        'Quiz Whiz',
        'Complete 3 quizzes',
        quizzes >= 3,
        Icons.emoji_events_rounded,
        const Color(0xFFE5A400),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.secondary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(26),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: Colors.white.withValues(alpha: 0.22),
                  child: const Icon(
                    Icons.school_rounded,
                    color: Colors.white,
                    size: 34,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        rank,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Learning ${learningLang.name} • Known ${knownLang.name}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.92),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$learned words learned • $streak-day streak',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.highlight,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Achievements',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          GridView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 126,
            ),
            children: achievements.map((a) {
              final unlocked = a.$3;
              final color = a.$5;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            a.$4,
                            color: unlocked ? color : AppColors.textSecondary,
                          ),
                          const Spacer(),
                          Icon(
                            unlocked
                                ? Icons.verified_rounded
                                : Icons.lock_outline_rounded,
                            size: 18,
                            color: unlocked ? color : AppColors.textSecondary,
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a.$1,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(a.$2, style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.primaryLight,
                    child: Icon(
                      Icons.analytics_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  title: const Text('Learning Progress & Analytics'),
                  subtitle: const Text('Detailed stats and quiz history'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ProgressScreen()),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.secondaryLight,
                    child: Icon(
                      Icons.today_rounded,
                      color: AppColors.secondary,
                    ),
                  ),
                  title: const Text('Daily Lesson'),
                  subtitle: Text('${settings.dailyGoal} words goal for today'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => DailyLessonsScreen(
                          onOpenFlashcards: onOpenFlashcards,
                          onOpenQuiz: onOpenQuiz,
                        ),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.successLight,
                    child: Icon(
                      Icons.translate_rounded,
                      color: AppColors.success,
                    ),
                  ),
                  title: const Text('Change Languages'),
                  subtitle: Text('${learningLang.name} → ${knownLang.name}'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            const LanguageSelectionScreen(isOnboarding: false),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.accentLight,
                    child: Icon(
                      Icons.settings_rounded,
                      color: AppColors.accent,
                    ),
                  ),
                  title: const Text('Settings'),
                  subtitle: const Text('Daily goal, theme, and speech speed'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
