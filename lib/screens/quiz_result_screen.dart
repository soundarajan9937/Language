import 'package:flutter/material.dart';

import '../models/language_option.dart';
import '../models/quiz_result.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';

class QuizResultScreen extends StatelessWidget {
  final QuizResult result;
  final VoidCallback onRetry;

  const QuizResultScreen({
    super.key,
    required this.result,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final history = appState.progress.quizHistory;
    final pct = result.percentage.round();
    final learningLang = SupportedLanguages.byCode(result.learningLanguage);
    final knownLang = SupportedLanguages.byCode(result.knownLanguage);
    final theme = Theme.of(context);

    final badgeColor = pct >= 75
        ? AppColors.success
        : pct >= 50
            ? AppColors.secondary
            : AppColors.accent;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Results'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [badgeColor, AppColors.primary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: badgeColor.withValues(alpha: 0.28),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$pct%',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Score',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  pct >= 75
                      ? 'Fantastic Work!'
                      : pct >= 50
                          ? 'Solid Practice!'
                          : 'Keep Going!',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  result.performanceMessage,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.92),
                  ),
                ),
                const SizedBox(height: 12),
                Chip(
                  label: Text(
                    '${learningLang.name} → ${knownLang.name} • ${result.category}',
                  ),
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  labelStyle: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                  side: BorderSide.none,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _ResultStatTile(
                  label: 'Total',
                  value: '${result.totalQuestions}',
                  color: AppColors.primary,
                  icon: Icons.help_outline_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ResultStatTile(
                  label: 'Correct',
                  value: '${result.correctAnswers}',
                  color: AppColors.success,
                  icon: Icons.check_circle_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ResultStatTile(
                  label: 'Wrong',
                  value: '${result.wrongAnswers}',
                  color: AppColors.accent,
                  icon: Icons.cancel_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    onRetry();
                  },
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('Retry Quiz'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.tune_rounded),
                  label: const Text('New Setup'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Recent Quiz History',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: history.take(5).map((item) {
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primaryLight,
                    child: Text(
                      '${item.score}%',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  title: Text('${item.category} (${item.difficulty})'),
                  subtitle: Text(
                    '${item.correctAnswers}/${item.totalQuestions} correct • ${item.learningLanguage.toUpperCase()}→${item.knownLanguage.toUpperCase()}',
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

class _ResultStatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _ResultStatTile({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 8),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(label, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
