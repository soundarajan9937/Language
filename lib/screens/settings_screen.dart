import 'package:flutter/material.dart';

import '../models/language_option.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import 'language_selection_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Learning Progress?'),
        content: const Text(
          'This will clear your learned words, flashcard study records, and quiz history stored locally.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.accent),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await AppStateScope.of(context).progress.resetAllProgress();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Learning progress has been reset.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final settings = appState.settings.current;
    final learningLang = SupportedLanguages.byCode(settings.learningLanguage);
    final knownLang = SupportedLanguages.byCode(settings.knownLanguage);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.primaryLight,
                child: const Icon(
                  Icons.translate_rounded,
                  color: AppColors.primary,
                ),
              ),
              title: const Text('Language Pair'),
              subtitle: Text(
                'Learning ${learningLang.name} • Known ${knownLang.name}',
              ),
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
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.flag_rounded, color: AppColors.success),
                      const SizedBox(width: 10),
                      Text(
                        'Daily Learning Goal',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${settings.dailyGoal} words/day',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: settings.dailyGoal.toDouble(),
                    min: 5,
                    max: 30,
                    divisions: 5,
                    label: '${settings.dailyGoal}',
                    onChanged: (value) {
                      appState.settings.updateDailyGoal(value.round());
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.palette_rounded,
                        color: AppColors.secondary,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Appearance',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: 'light',
                        label: Text('Light'),
                        icon: Icon(Icons.light_mode_rounded),
                      ),
                      ButtonSegment(
                        value: 'dark',
                        label: Text('Dark'),
                        icon: Icon(Icons.dark_mode_rounded),
                      ),
                      ButtonSegment(
                        value: 'system',
                        label: Text('System'),
                        icon: Icon(Icons.settings_suggest_rounded),
                      ),
                    ],
                    selected: {settings.themeMode},
                    onSelectionChanged: (values) {
                      appState.settings.updateThemeMode(values.first);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.record_voice_over_rounded,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Pronunciation Speed',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${(settings.ttsSpeechRate * 2).toStringAsFixed(1)}x',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: settings.ttsSpeechRate,
                    min: 0.25,
                    max: 0.70,
                    divisions: 9,
                    onChanged: (value) {
                      appState.settings.updateSpeechRate(value);
                    },
                  ),
                  Text(
                    'Pronunciation relies on your device\'s installed Text-to-Speech voices.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final res = await appState.tts.speak(
                        text: learningLang.greetingSample,
                        languageCode: learningLang.code,
                        speechRate: settings.ttsSpeechRate,
                        itemId: 'test_voice',
                      );
                      if (!res.success && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(res.message ?? 'Voice unavailable.'),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.volume_up_rounded),
                    label: Text('Test ${learningLang.name} Voice'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.accentLight,
                child: Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.accent,
                ),
              ),
              title: const Text('Reset Learning Progress'),
              subtitle: const Text(
                'Clear learned words, flashcards, and quiz history',
              ),
              onTap: () => _confirmReset(context),
            ),
          ),
        ],
      ),
    );
  }
}
