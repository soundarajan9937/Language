import 'package:flutter/material.dart';

import '../data/vocabulary_data.dart';
import '../models/language_option.dart';
import '../services/app_state.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../widgets/category_card.dart';
import '../widgets/progress_card.dart';
import '../widgets/weekly_activity_chart.dart';
import 'daily_lessons_screen.dart';
import 'language_selection_screen.dart';
import 'progress_screen.dart';

class HomeScreen extends StatelessWidget {
  final ValueChanged<String> onSelectCategory;
  final VoidCallback onContinueLearning;
  final VoidCallback onOpenFlashcards;
  final VoidCallback onOpenQuiz;

  const HomeScreen({
    super.key,
    required this.onSelectCategory,
    required this.onContinueLearning,
    required this.onOpenFlashcards,
    required this.onOpenQuiz,
  });

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final settings = appState.settings.current;
    final allVocab = appState.vocabulary.cachedAll;
    final learningLang = SupportedLanguages.byCode(settings.learningLanguage);
    final knownLang = SupportedLanguages.byCode(settings.knownLanguage);

    final totalWords = allVocab.length;
    final learnedCount = appState.progress.learnedWordsCount;
    final flashcardsStudied = appState.progress.flashcardsStudiedCount;
    final quizzesCompleted = appState.progress.quizzesCompletedCount;
    final avgScore = appState.progress.averageQuizScore;
    final streak = appState.progress.currentStreakDays;
    final todayActivity = appState.progress.todayActivityCount;
    final dailyGoalRatio =
        settings.dailyGoal == 0 ? 0.0 : todayActivity / settings.dailyGoal;

    final recent = appState.progress.recentActivities(
      allVocab,
      settings.learningLanguage,
    );
    final weeklyPoints = appState.progress.weeklyActivityPoints();
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
          children: [
            // Header: App Logo, Title, Language Shortcut
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.secondary],
                    ),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.translate_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'LANGUAGE LEARNING APP',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                        ),
                      ),
                      Text(
                        'Ready to learn ${learningLang.name}?',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            const LanguageSelectionScreen(isOnboarding: false),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${learningLang.shortCode} → ${knownLang.shortCode}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.swap_horiz_rounded,
                          size: 16,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Hero Daily Goal & Continue Learning Banner
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, Color(0xFF5D7CF7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(26),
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.local_fire_department_rounded,
                              color: AppColors.highlight,
                              size: 18,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$streak day streak',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Text(
                        learningLang.greetingSample,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppColors.highlight,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Daily Learning Goal',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$todayActivity of ${settings.dailyGoal} activities completed today',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(
                        begin: 0,
                        end: dailyGoalRatio.clamp(0.0, 1.0),
                      ),
                      duration: const Duration(milliseconds: 500),
                      builder: (context, val, _) {
                        return LinearProgressIndicator(
                          value: val,
                          minHeight: 10,
                          backgroundColor: Colors.white.withValues(alpha: 0.24),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.highlight,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: onContinueLearning,
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.primary,
                          ),
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: const Text('Continue Learning'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      FilledButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => DailyLessonsScreen(
                                onOpenFlashcards: onOpenFlashcards,
                                onOpenQuiz: onOpenQuiz,
                              ),
                            ),
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.today_rounded, size: 18),
                        label: const Text('Daily'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Progress Summary Cards
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Your Progress',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ProgressScreen()),
                    );
                  },
                  child: const Text('View Analytics'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 168,
              ),
              children: [
                ProgressCard(
                  title: 'Words Learned',
                  value: '$learnedCount',
                  subtitle: 'of $totalWords vocabulary',
                  icon: Icons.check_circle_rounded,
                  color: AppColors.success,
                  progress: totalWords == 0 ? 0 : learnedCount / totalWords,
                  onTap: onContinueLearning,
                ),
                ProgressCard(
                  title: 'Flashcards',
                  value: '$flashcardsStudied',
                  subtitle: 'cards studied',
                  icon: Icons.style_rounded,
                  color: AppColors.secondary,
                  progress:
                      totalWords == 0 ? 0 : flashcardsStudied / totalWords,
                  onTap: onOpenFlashcards,
                ),
                ProgressCard(
                  title: 'Quizzes Done',
                  value: '$quizzesCompleted',
                  subtitle: 'practice sessions',
                  icon: Icons.quiz_rounded,
                  color: AppColors.accent,
                  onTap: onOpenQuiz,
                ),
                ProgressCard(
                  title: 'Avg Quiz Score',
                  value: '${avgScore.round()}%',
                  subtitle: quizzesCompleted == 0
                      ? 'Take a quiz!'
                      : 'across all quizzes',
                  icon: Icons.emoji_events_rounded,
                  color: const Color(0xFFE5A400),
                  progress: avgScore / 100,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ProgressScreen()),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Weekly chart
            WeeklyActivityChart(points: weeklyPoints),
            const SizedBox(height: 20),

            // Vocabulary Categories
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Vocabulary Categories',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  '${VocabularyCategories.all.length} topics',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 10),
            GridView.builder(
              itemCount: VocabularyCategories.all.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 132,
              ),
              itemBuilder: (context, index) {
                final cat = VocabularyCategories.all[index];
                final catWords =
                    allVocab.where((v) => v.category == cat).toList();
                final catLearned = catWords
                    .where((v) => appState.progress.isLearned(v.id))
                    .length;
                final color = AppColors
                    .categoryPalette[index % AppColors.categoryPalette.length];

                return CategoryCard(
                  category: cat,
                  learnedCount: catLearned,
                  totalCount: catWords.length,
                  color: color,
                  onTap: () => onSelectCategory(cat),
                );
              },
            ),
            const SizedBox(height: 22),

            // Recent Activity
            Text(
              'Recent Activity',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            if (recent.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.rocket_launch_rounded,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          'Start learning words, flipping flashcards, or taking a quiz to see your recent activity here.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Card(
                child: Column(
                  children: recent.take(5).map((item) {
                    final icon = switch (item.type) {
                      ActivityType.learnedWord => Icons.check_circle_rounded,
                      ActivityType.flashcard => Icons.style_rounded,
                      ActivityType.quiz => Icons.quiz_rounded,
                    };
                    final color = switch (item.type) {
                      ActivityType.learnedWord => AppColors.success,
                      ActivityType.flashcard => AppColors.secondary,
                      ActivityType.quiz => AppColors.accent,
                    };
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: color.withValues(alpha: 0.14),
                        child: Icon(icon, color: color, size: 20),
                      ),
                      title: Text(
                        item.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(item.subtitle),
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
