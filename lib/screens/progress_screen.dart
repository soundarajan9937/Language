import 'package:flutter/material.dart';

import '../data/vocabulary_data.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/progress_card.dart';
import '../widgets/weekly_activity_chart.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final allVocab = appState.vocabulary.cachedAll;
    final total = allVocab.length;
    final learned = appState.progress.learnedWordsCount;
    final unlearned = appState.progress.unlearnedWordsCount(total);
    final flashcards = appState.progress.flashcardsStudiedCount;
    final quizzes = appState.progress.quizzesCompletedCount;
    final avgScore = appState.progress.averageQuizScore;
    final streak = appState.progress.currentStreakDays;
    final weekly = appState.progress.weeklyActivityPoints();
    final history = appState.progress.quizHistory;
    final masteryRatio = total == 0 ? 0.0 : learned / total;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Learning Progress'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.secondary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(26),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Overall Vocabulary Mastery',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$learned learned • $unlearned remaining out of $total words',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: masteryRatio.clamp(0.0, 1.0),
                    minHeight: 11,
                    backgroundColor: Colors.white.withValues(alpha: 0.24),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.highlight,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${(masteryRatio * 100).round()}% completed • $streak-day streak',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppColors.highlight,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GridView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 164,
            ),
            children: [
              ProgressCard(
                title: 'Learned Words',
                value: '$learned',
                subtitle: '$unlearned unlearned',
                icon: Icons.check_circle_rounded,
                color: AppColors.success,
              ),
              ProgressCard(
                title: 'Flashcards',
                value: '$flashcards',
                subtitle: 'cards reviewed',
                icon: Icons.style_rounded,
                color: AppColors.secondary,
              ),
              ProgressCard(
                title: 'Quiz Attempts',
                value: '$quizzes',
                subtitle: 'saved in SQLite',
                icon: Icons.quiz_rounded,
                color: AppColors.accent,
              ),
              ProgressCard(
                title: 'Average Score',
                value: '${avgScore.round()}%',
                subtitle: 'quiz performance',
                icon: Icons.emoji_events_rounded,
                color: const Color(0xFFE5A400),
              ),
            ],
          ),
          const SizedBox(height: 16),
          WeeklyActivityChart(points: weekly),
          const SizedBox(height: 18),
          Text(
            'Progress by Category',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: List.generate(VocabularyCategories.all.length, (i) {
                  final cat = VocabularyCategories.all[i];
                  final items = allVocab.where((v) => v.category == cat).toList();
                  final done = items
                      .where((v) => appState.progress.isLearned(v.id))
                      .length;
                  final ratio = items.isEmpty ? 0.0 : done / items.length;
                  final color = AppColors
                      .categoryPalette[i % AppColors.categoryPalette.length];

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(cat, style: theme.textTheme.labelLarge),
                            const Spacer(),
                            Text(
                              '$done/${items.length}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: color,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: ratio.clamp(0.0, 1.0),
                            minHeight: 7,
                            backgroundColor: color.withValues(alpha: 0.14),
                            valueColor: AlwaysStoppedAnimation<Color>(color),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Quiz History',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          if (history.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  'No quizzes completed yet. Head to the Quiz tab to start practicing!',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            )
          else
            Card(
              child: Column(
                children: history.map((q) {
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primaryLight,
                      child: Text(
                        '${q.score}%',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    title: Text('${q.category} • ${q.difficulty.toUpperCase()}'),
                    subtitle: Text(
                      '${q.correctAnswers}/${q.totalQuestions} correct • ${q.learningLanguage.toUpperCase()} → ${q.knownLanguage.toUpperCase()}',
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}
