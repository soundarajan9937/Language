import 'package:flutter/material.dart';

import '../models/language_option.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import 'main_shell.dart';

class LanguageSelectionScreen extends StatefulWidget {
  final bool isOnboarding;

  const LanguageSelectionScreen({super.key, this.isOnboarding = true});

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  late String _learningCode;
  late String _knownCode;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final settings = AppStateScope.of(context).settings.current;
      _learningCode = settings.learningLanguage;
      _knownCode = settings.knownLanguage;
      if (_learningCode == _knownCode) {
        _knownCode = _learningCode == 'en' ? 'es' : 'en';
      }
      _initialized = true;
    }
  }

  void _selectLearningLanguage(String code) {
    setState(() {
      if (_knownCode == code) {
        _knownCode = _learningCode;
      }
      _learningCode = code;
    });
  }

  void _selectKnownLanguage(String code) {
    setState(() {
      if (_learningCode == code) {
        _learningCode = _knownCode;
      }
      _knownCode = code;
    });
  }

  Future<void> _saveAndContinue() async {
    final appState = AppStateScope.of(context);
    await appState.settings.updateLanguages(
      learningLanguage: _learningCode,
      knownLanguage: _knownCode,
    );

    if (!mounted) return;
    if (widget.isOnboarding) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, _, _) => const MainShell(),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Languages'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.secondary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pick Your Language Pair',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Translations and examples are served offline from our curated 110-word dataset across 5 supported languages.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.92),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'I want to learn',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          _LanguageGrid(
            selectedCode: _learningCode,
            onSelect: _selectLearningLanguage,
          ),
          const SizedBox(height: 24),
          Text(
            'Translate into (Known language)',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          _LanguageGrid(
            selectedCode: _knownCode,
            onSelect: _selectKnownLanguage,
          ),
          const SizedBox(height: 28),
          SizedBox(
            height: 54,
            child: FilledButton.icon(
              onPressed: _saveAndContinue,
              icon: const Icon(Icons.check_rounded),
              label: Text(
                widget.isOnboarding ? 'Start Learning' : 'Save Language Pair',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageGrid extends StatelessWidget {
  final String selectedCode;
  final ValueChanged<String> onSelect;

  const _LanguageGrid({
    required this.selectedCode,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: SupportedLanguages.all.map((lang) {
        final isSelected = lang.code == selectedCode;
        return SizedBox(
          width: (MediaQuery.of(context).size.width - 50) / 2,
          child: InkWell(
            onTap: () => onSelect(lang.code),
            borderRadius: BorderRadius.circular(18),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isSelected
                    ? lang.color.withValues(alpha: 0.14)
                    : (theme.cardTheme.color ?? Colors.white),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isSelected ? lang.color : AppColors.border,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: lang.color.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      lang.shortCode,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: lang.color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lang.name,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          lang.nativeName,
                          style: theme.textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (isSelected)
                    Icon(Icons.check_circle_rounded, color: lang.color, size: 20),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
