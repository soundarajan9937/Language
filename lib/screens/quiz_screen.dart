import 'package:flutter/material.dart';

import '../data/vocabulary_data.dart';
import '../models/language_option.dart';
import '../models/quiz_question.dart';
import '../models/quiz_result.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import 'quiz_result_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  String _selectedCategory = 'All';
  String _selectedDifficulty = 'all';
  int _questionCount = 5;

  List<QuizQuestion>? _activeQuestions;
  int _currentQuestionIndex = 0;
  int? _selectedOptionIndex;
  int _correctCount = 0;

  void _startQuiz() {
    final appState = AppStateScope.of(context);
    final settings = appState.settings.current;
    final questions = appState.quiz.generateQuestions(
      allVocabulary: appState.vocabulary.cachedAll,
      learningLanguage: settings.learningLanguage,
      knownLanguage: settings.knownLanguage,
      category: _selectedCategory,
      difficulty: _selectedDifficulty,
      questionCount: _questionCount,
    );

    if (questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Not enough matching vocabulary entries for this language pair.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _activeQuestions = questions;
      _currentQuestionIndex = 0;
      _selectedOptionIndex = null;
      _correctCount = 0;
    });
  }

  void _selectAnswer(int optionIndex) {
    if (_selectedOptionIndex != null || _activeQuestions == null) return;
    final current = _activeQuestions![_currentQuestionIndex];
    final isCorrect = optionIndex == current.correctIndex;
    setState(() {
      _selectedOptionIndex = optionIndex;
      if (isCorrect) {
        _correctCount++;
      }
    });
  }

  Future<void> _nextOrFinish() async {
    final questions = _activeQuestions;
    if (questions == null) return;

    if (_currentQuestionIndex < questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _selectedOptionIndex = null;
      });
      return;
    }

    final appState = AppStateScope.of(context);
    final settings = appState.settings.current;
    final total = questions.length;
    final percentageScore = ((_correctCount / total) * 100).round();

    final savedResult = await appState.progress.recordQuizResult(
      QuizResult(
        learningLanguage: settings.learningLanguage,
        knownLanguage: settings.knownLanguage,
        category: _selectedCategory,
        difficulty: _selectedDifficulty,
        totalQuestions: total,
        correctAnswers: _correctCount,
        score: percentageScore,
        createdAt: DateTime.now(),
      ),
    );

    if (!mounted) return;
    setState(() {
      _activeQuestions = null;
      _selectedOptionIndex = null;
    });

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => QuizResultScreen(
          result: savedResult,
          onRetry: _startQuiz,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final settings = appState.settings.current;
    final learningLang = SupportedLanguages.byCode(settings.learningLanguage);
    final knownLang = SupportedLanguages.byCode(settings.knownLanguage);

    if (_activeQuestions != null) {
      return _buildActiveQuiz(context, learningLang, knownLang);
    }

    return _buildSetupView(context, learningLang, knownLang);
  }

  Widget _buildSetupView(
    BuildContext context,
    SupportedLanguage learningLang,
    SupportedLanguage knownLang,
  ) {
    final theme = Theme.of(context);
    final categories = ['All', ...VocabularyCategories.all];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Practice Quiz'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.accent, AppColors.primary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(26),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.quiz_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Test Your Knowledge',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Translate from ${learningLang.name} to ${knownLang.name}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.92),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            '1. Select Category',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: categories.map((cat) {
              final selected = _selectedCategory == cat;
              return ChoiceChip(
                label: Text(cat),
                selected: selected,
                onSelected: (_) => setState(() => _selectedCategory = cat),
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(
                  color: selected ? Colors.white : null,
                  fontWeight: FontWeight.w600,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Text(
            '2. Select Difficulty',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              ('all', 'Mixed'),
              ('easy', 'Easy'),
              ('medium', 'Medium'),
              ('hard', 'Hard'),
            ].map((entry) {
              final selected = _selectedDifficulty == entry.$1;
              return ChoiceChip(
                label: Text(entry.$2),
                selected: selected,
                onSelected: (_) =>
                    setState(() => _selectedDifficulty = entry.$1),
                selectedColor: AppColors.secondary,
                labelStyle: TextStyle(
                  color: selected ? Colors.white : null,
                  fontWeight: FontWeight.w600,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Text(
            '3. Number of Questions',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            children: [5, 10, 15, 20].map((count) {
              final selected = _questionCount == count;
              return ChoiceChip(
                label: Text('$count Questions'),
                selected: selected,
                onSelected: (_) => setState(() => _questionCount = count),
                selectedColor: AppColors.success,
                labelStyle: TextStyle(
                  color: selected ? Colors.white : null,
                  fontWeight: FontWeight.w600,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 28),
          SizedBox(
            height: 54,
            child: FilledButton.icon(
              onPressed: _startQuiz,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Start Practice Quiz'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveQuiz(
    BuildContext context,
    SupportedLanguage learningLang,
    SupportedLanguage knownLang,
  ) {
    final questions = _activeQuestions!;
    final current = questions[_currentQuestionIndex];
    final hasAnswered = _selectedOptionIndex != null;
    final isCorrect = _selectedOptionIndex == current.correctIndex;
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Question ${_currentQuestionIndex + 1} of ${questions.length}',
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _activeQuestions = null;
                _selectedOptionIndex = null;
              });
            },
            child: const Text('Exit'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: (_currentQuestionIndex + 1) / questions.length,
              minHeight: 9,
              backgroundColor: AppColors.primaryLight,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
          const SizedBox(height: 18),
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
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        '${current.category} • ${current.difficulty.toUpperCase()}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () async {
                        final res = await appState.tts.speak(
                          text: current.promptWord,
                          languageCode: learningLang.code,
                          speechRate: appState.settings.current.ttsSpeechRate,
                          itemId: current.id,
                        );
                        if (!res.success && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                res.message ?? 'Voice unavailable.',
                              ),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.volume_up_rounded),
                      color: Colors.white,
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'What does this ${learningLang.name} word mean in ${knownLang.name}?',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  current.promptWord,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          ...List.generate(current.options.length, (index) {
            final optionText = current.options[index];
            final optionLetters = ['A', 'B', 'C', 'D'];
            final isSelected = _selectedOptionIndex == index;
            final isRightOption = current.correctIndex == index;

            Color borderColor = AppColors.border;
            Color fillColor = theme.cardTheme.color ?? Colors.white;
            Color badgeBg = AppColors.primaryLight;
            Color badgeFg = AppColors.primary;

            if (hasAnswered) {
              if (isRightOption) {
                borderColor = AppColors.success;
                fillColor = AppColors.successLight;
                badgeBg = AppColors.success;
                badgeFg = Colors.white;
              } else if (isSelected) {
                borderColor = AppColors.accent;
                fillColor = AppColors.accentLight;
                badgeBg = AppColors.accent;
                badgeFg = Colors.white;
              }
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                onTap: hasAnswered ? null : () => _selectAnswer(index),
                borderRadius: BorderRadius.circular(18),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: fillColor,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: borderColor, width: 1.6),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          optionLetters[index],
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: badgeFg,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          optionText,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: hasAnswered && (isRightOption || isSelected)
                                ? AppColors.textPrimary
                                : null,
                          ),
                        ),
                      ),
                      if (hasAnswered && isRightOption)
                        const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.success,
                        ),
                      if (hasAnswered && isSelected && !isRightOption)
                        const Icon(
                          Icons.cancel_rounded,
                          color: AppColors.accent,
                        ),
                    ],
                  ),
                ),
              ),
            );
          }),
          if (hasAnswered) ...[
            const SizedBox(height: 6),
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isCorrect ? AppColors.successLight : AppColors.accentLight,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isCorrect ? AppColors.success : AppColors.accent,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        isCorrect
                            ? Icons.celebration_rounded
                            : Icons.info_outline_rounded,
                        color: isCorrect ? AppColors.success : AppColors.accent,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isCorrect
                              ? 'Correct!'
                              : 'Incorrect • Correct answer: ${current.correctAnswer}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    current.explanation,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: _nextOrFinish,
                icon: Icon(
                  _currentQuestionIndex < questions.length - 1
                      ? Icons.arrow_forward_rounded
                      : Icons.flag_rounded,
                ),
                label: Text(
                  _currentQuestionIndex < questions.length - 1
                      ? 'Next Question'
                      : 'Finish Quiz',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
