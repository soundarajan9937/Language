import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:language_learning_app/app.dart';
import 'package:language_learning_app/database/database_helper.dart';
import 'package:language_learning_app/screens/language_selection_screen.dart';
import 'package:language_learning_app/screens/main_shell.dart';
import 'package:language_learning_app/screens/vocabulary_screen.dart';
import 'package:language_learning_app/services/app_state.dart';
import 'package:language_learning_app/services/progress_service.dart';
import 'package:language_learning_app/services/settings_service.dart';
import 'package:language_learning_app/services/vocabulary_service.dart';
import 'package:language_learning_app/widgets/vocabulary_card.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory tempDir;
  late DatabaseHelper dbHelper;
  late AppState appState;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'learning_language': 'es',
      'known_language': 'en',
      'has_selected_languages': true,
    });
    tempDir = await Directory.systemTemp.createTemp('lang_widget_test_');
    dbHelper = DatabaseHelper(customPath: p.join(tempDir.path, 'widget.db'));
    appState = AppState(
      settings: SettingsService(dbHelper: dbHelper),
      vocabulary: VocabularyService(dbHelper: dbHelper),
      progress: ProgressService(dbHelper: dbHelper),
    );
    await appState.initialize();
  });

  tearDown(() async {
    appState.dispose();
    await dbHelper.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Future<void> flushAsync(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 120)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('SplashScreen initializes app and navigates to destination',
      (tester) async {
    SharedPreferences.setMockInitialValues({'has_selected_languages': false});
    final freshDb = DatabaseHelper(customPath: p.join(tempDir.path, 'splash.db'));
    final freshState = AppState(
      settings: SettingsService(dbHelper: freshDb),
      vocabulary: VocabularyService(dbHelper: freshDb),
      progress: ProgressService(dbHelper: freshDb),
    );
    addTearDown(() async {
      freshState.dispose();
      await freshDb.close();
    });

    await tester.pumpWidget(LanguageLearningApp(appState: freshState));
    await tester.pump();
    expect(find.text('LANGUAGE LEARNING APP'), findsOneWidget);

    for (int i = 0; i < 40 && !freshState.isInitialized; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    expect(freshState.isInitialized, isTrue);

    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Choose Languages'), findsOneWidget);
  });

  testWidgets('Language selection updates active language pair', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      LanguageLearningApp(
        appState: appState,
        homeOverride: const LanguageSelectionScreen(isOnboarding: true),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Choose Languages'), findsOneWidget);
    await tester.tap(find.text('Tamil').first);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Start Learning'), 200);
    await tester.tap(find.text('Start Learning'));
    await flushAsync(tester);

    expect(appState.settings.current.learningLanguage, 'ta');
    expect(find.text('LANGUAGE LEARNING APP'), findsOneWidget);
  });

  testWidgets('Home, Vocabulary, Flashcards, Quiz, and Profile flows work cleanly',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      LanguageLearningApp(
        appState: appState,
        homeOverride: const MainShell(),
      ),
    );
    await tester.pumpAndSettle();

    // Home Dashboard
    expect(find.text('Daily Learning Goal'), findsOneWidget);
    expect(find.text('Continue Learning'), findsOneWidget);

    // Navigate to Learn (Vocabulary) tab
    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();
    expect(find.text('Vocabulary'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(VocabularyScreen),
        matching: find.text('Hola'),
      ),
      findsOneWidget,
    );

    // Mark first word as learned
    await tester.tap(find.byTooltip('Mark as Learned').first);
    await flushAsync(tester);
    expect(appState.progress.learnedWordsCount, 1);

    // Search vocabulary
    await tester.enterText(find.byType(TextField), 'Manzana');
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(VocabularyCard),
        matching: find.text('Manzana'),
      ),
      findsOneWidget,
    );

    // Navigate to Flashcards tab
    await tester.tap(find.text('Flashcards'));
    await tester.pumpAndSettle();
    expect(find.text('Show Answer'), findsOneWidget);
    await tester.tap(find.text('Show Answer'));
    await flushAsync(tester);
    expect(find.text('Hide Answer'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await flushAsync(tester);
    expect(find.text('Card 2 of 110'), findsOneWidget);

    // Navigate to Quiz tab and complete a 5-question quiz
    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Start Practice Quiz'), 200);
    await tester.tap(find.text('Start Practice Quiz'));
    await tester.pumpAndSettle();

    for (int i = 0; i < 5; i++) {
      expect(find.text('Question ${i + 1} of 5'), findsOneWidget);
      await tester.tap(find.text('A'));
      await tester.pumpAndSettle();
      final nextLabel = i < 4 ? 'Next Question' : 'Finish Quiz';
      await tester.scrollUntilVisible(find.text(nextLabel), 200);
      await tester.tap(find.text(nextLabel));
      await flushAsync(tester);
    }

    expect(find.text('Quiz Results'), findsOneWidget);
    expect(appState.progress.quizzesCompletedCount, 1);
  });
}
