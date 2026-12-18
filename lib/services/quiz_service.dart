import 'dart:math';

import '../models/language_option.dart';
import '../models/quiz_question.dart';
import '../models/vocabulary.dart';

class QuizService {
  final Random _random;

  QuizService({Random? random}) : _random = random ?? Random();

  List<QuizQuestion> generateQuestions({
    required List<Vocabulary> allVocabulary,
    required String learningLanguage,
    required String knownLanguage,
    String category = 'All',
    String difficulty = 'all',
    int questionCount = 10,
  }) {
    final validPool = allVocabulary
        .where((v) => v.hasPair(learningLanguage, knownLanguage))
        .toList();

    List<Vocabulary> filtered = validPool.where((v) {
      final matchesCategory = category == 'All' || v.category == category;
      final matchesDifficulty =
          difficulty == 'all' || v.difficulty == difficulty;
      return matchesCategory && matchesDifficulty;
    }).toList();

    // If a specific category + difficulty combination has fewer entries than
    // requested, broaden difficulty within the same category before falling back.
    if (filtered.length < questionCount && difficulty != 'all') {
      filtered = validPool
          .where((v) => category == 'All' || v.category == category)
          .toList();
    }

    if (filtered.isEmpty) {
      return const [];
    }

    final shuffledTargets = List<Vocabulary>.from(filtered)..shuffle(_random);
    final selected = shuffledTargets.take(questionCount).toList();
    final learningLangName = SupportedLanguages.byCode(learningLanguage).name;
    final knownLangName = SupportedLanguages.byCode(knownLanguage).name;

    final questions = <QuizQuestion>[];

    for (int i = 0; i < selected.length; i++) {
      final item = selected[i];
      final promptWord = item.translationFor(learningLanguage)!;
      final correctAnswer = item.translationFor(knownLanguage)!;

      // Prefer distractors from the same category, then from the wider pool.
      final distractorCandidates = <String>{};
      final sameCategory = validPool
          .where((v) => v.id != item.id && v.category == item.category)
          .toList()
        ..shuffle(_random);
      for (final candidate in sameCategory) {
        final text = candidate.translationFor(knownLanguage);
        if (text != null && text != correctAnswer) {
          distractorCandidates.add(text);
        }
        if (distractorCandidates.length >= 3) break;
      }

      if (distractorCandidates.length < 3) {
        final otherPool = validPool.where((v) => v.id != item.id).toList()
          ..shuffle(_random);
        for (final candidate in otherPool) {
          final text = candidate.translationFor(knownLanguage);
          if (text != null && text != correctAnswer) {
            distractorCandidates.add(text);
          }
          if (distractorCandidates.length >= 3) break;
        }
      }

      if (distractorCandidates.length < 3) {
        continue;
      }

      final options = <String>[
        correctAnswer,
        ...distractorCandidates.take(3),
      ]..shuffle(_random);

      final correctIndex = options.indexOf(correctAnswer);
      final exampleLearning = item.exampleFor(learningLanguage);
      final exampleKnown = item.exampleFor(knownLanguage);
      final explanation = StringBuffer(
        '"$promptWord" ($learningLangName) means "$correctAnswer" ($knownLangName) in ${item.category}.',
      );
      if (exampleLearning != null && exampleKnown != null) {
        explanation.write(' Example: $exampleLearning ($exampleKnown)');
      }

      questions.add(
        QuizQuestion(
          id: 'q_${i}_${item.id}',
          vocabularyId: item.id,
          category: item.category,
          difficulty: item.difficulty,
          promptWord: promptWord,
          promptExample: exampleLearning,
          options: options,
          correctIndex: correctIndex,
          correctAnswer: correctAnswer,
          explanation: explanation.toString(),
        ),
      );
    }

    return questions;
  }
}
