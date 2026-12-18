import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:language_learning_app/data/vocabulary_data.dart';
import 'package:language_learning_app/database/database_helper.dart';
import 'package:language_learning_app/models/language_option.dart';
import 'package:language_learning_app/models/quiz_result.dart';
import 'package:language_learning_app/models/vocabulary.dart';
import 'package:language_learning_app/services/progress_service.dart';
import 'package:language_learning_app/services/quiz_service.dart';
import 'package:language_learning_app/services/settings_service.dart';
import 'package:language_learning_app/services/vocabulary_service.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  group('Vocabulary Dataset Validation', () {
    test('contains at least 100 entries across all 10 categories and 5 languages', () {
      expect(initialVocabularyDataset.length, greaterThanOrEqualTo(100));
      expect(VocabularyCategories.all.length, 10);

      for (final category in VocabularyCategories.all) {
        final inCat = initialVocabularyDataset
            .where((v) => v.category == category)
            .toList();
        expect(
          inCat.length,
          greaterThanOrEqualTo(10),
          reason: 'Category $category should have entries',
        );
      }

      for (final vocab in initialVocabularyDataset) {
        for (final lang in SupportedLanguages.all) {
          expect(
            vocab.translationFor(lang.code),
            isNotNull,
            reason: '${vocab.id} missing translation for ${lang.code}',
          );
          expect(
            vocab.exampleFor(lang.code),
            isNotNull,
            reason: '${vocab.id} missing example for ${lang.code}',
          );
        }
      }
    });

    test('handles missing translation pairs explicitly', () {
      const partial = Vocabulary(
        id: 'partial_1',
        category: 'Greetings',
        translations: {'en': 'Hello'},
        exampleSentences: {'en': 'Hello!'},
        difficulty: 'easy',
      );

      expect(partial.translationFor('en'), 'Hello');
      expect(partial.translationFor('ta'), isNull);
      expect(partial.hasPair('en', 'ta'), isFalse);
    });
  });

  group('SQLite Persistence & Services', () {
    late Directory tempDir;
    late String dbPath;
    late DatabaseHelper dbHelper;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      tempDir = await Directory.systemTemp.createTemp('lang_app_test_');
      dbPath = p.join(tempDir.path, 'test_app.db');
      dbHelper = DatabaseHelper(customPath: dbPath);
    });

    tearDown(() async {
      await dbHelper.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('persists learned words, flashcard progress, quiz history, and settings', () async {
      final vocabService = VocabularyService(dbHelper: dbHelper);
      final all = await vocabService.loadAll();
      expect(all.length, initialVocabularyDataset.length);

      final progress = ProgressService(dbHelper: dbHelper);
      await progress.load();

      await progress.toggleLearned('greet_01');
      await progress.markFlashcardStudied('greet_01');
      await progress.markFlashcardStudied('food_01');

      await progress.recordQuizResult(
        QuizResult(
          learningLanguage: 'fr',
          knownLanguage: 'en',
          category: 'Food',
          difficulty: 'easy',
          totalQuestions: 5,
          correctAnswers: 4,
          score: 80,
          createdAt: DateTime.now(),
        ),
      );

      final settings = SettingsService(dbHelper: dbHelper);
      await settings.load();
      await settings.updateLanguages(
        learningLanguage: 'ta',
        knownLanguage: 'en',
      );
      await settings.updateDailyGoal(15);
      await settings.updateThemeMode('dark');

      await dbHelper.close();

      // Reopen database with fresh instances to simulate app restart.
      final reopenedHelper = DatabaseHelper(customPath: dbPath);
      final reopenedProgress = ProgressService(dbHelper: reopenedHelper);
      await reopenedProgress.load();

      expect(reopenedProgress.isLearned('greet_01'), isTrue);
      expect(reopenedProgress.isFlashcardStudied('greet_01'), isTrue);
      expect(reopenedProgress.isFlashcardStudied('food_01'), isTrue);
      expect(reopenedProgress.learnedWordsCount, 1);
      expect(reopenedProgress.flashcardsStudiedCount, 2);
      expect(reopenedProgress.quizzesCompletedCount, 1);
      expect(reopenedProgress.averageQuizScore, 80);
      expect(reopenedProgress.currentStreakDays, 1);

      final reopenedSettings = SettingsService(dbHelper: reopenedHelper);
      await reopenedSettings.load();
      expect(reopenedSettings.current.learningLanguage, 'ta');
      expect(reopenedSettings.current.knownLanguage, 'en');
      expect(reopenedSettings.current.dailyGoal, 15);
      expect(reopenedSettings.current.themeMode, 'dark');

      await reopenedHelper.close();
    });

    test('filters vocabulary by category, difficulty, and query', () async {
      final vocabService = VocabularyService(dbHelper: dbHelper);
      await vocabService.loadAll();

      final foodItems = vocabService.filter(
        category: 'Food',
        learningLanguage: 'es',
        knownLanguage: 'en',
      );
      expect(foodItems.length, 11);

      final searchMatches = vocabService.filter(
        query: 'Manzana',
        learningLanguage: 'es',
        knownLanguage: 'en',
      );
      expect(searchMatches.any((v) => v.id == 'food_07'), isTrue);
    });

    test('generates 4-option quizzes with accurate answers and explanations', () {
      final quizService = QuizService();
      final questions = quizService.generateQuestions(
        allVocabulary: initialVocabularyDataset,
        learningLanguage: 'hi',
        knownLanguage: 'en',
        category: 'Travel',
        difficulty: 'all',
        questionCount: 5,
      );

      expect(questions.length, 5);
      for (final q in questions) {
        expect(q.options.length, 4);
        expect(q.options.toSet().length, 4);
        expect(q.options[q.correctIndex], q.correctAnswer);
        expect(q.explanation, isNotEmpty);
      }
    });
  });
}
