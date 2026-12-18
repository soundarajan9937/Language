import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../data/vocabulary_data.dart';
import '../models/app_settings.dart';
import '../models/learning_progress.dart';
import '../models/quiz_result.dart';
import '../models/vocabulary.dart';

class DatabaseHelper {
  static const String databaseName = 'language_learning_app.db';
  static const int databaseVersion = 1;

  static const String tableVocabulary = 'Vocabulary';
  static const String tableLearningProgress = 'LearningProgress';
  static const String tableQuizHistory = 'QuizHistory';
  static const String tableSettings = 'Settings';

  Database? _database;
  final String? customPath;

  DatabaseHelper({this.customPath});

  static final DatabaseHelper instance = DatabaseHelper();

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final String path;
    if (customPath != null) {
      path = customPath!;
    } else {
      final dbDir = await getDatabasesPath();
      path = p.join(dbDir, databaseName);
    }

    return openDatabase(
      path,
      version: databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableVocabulary (
        id TEXT PRIMARY KEY,
        category TEXT NOT NULL,
        translations TEXT NOT NULL,
        exampleSentences TEXT NOT NULL,
        difficulty TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableLearningProgress (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        vocabularyId TEXT NOT NULL UNIQUE,
        isLearned INTEGER NOT NULL DEFAULT 0,
        isFlashcardStudied INTEGER NOT NULL DEFAULT 0,
        lastStudiedAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableQuizHistory (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        learningLanguage TEXT NOT NULL,
        knownLanguage TEXT NOT NULL,
        category TEXT NOT NULL DEFAULT 'All',
        difficulty TEXT NOT NULL DEFAULT 'easy',
        totalQuestions INTEGER NOT NULL,
        correctAnswers INTEGER NOT NULL,
        score INTEGER NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableSettings (
        id INTEGER PRIMARY KEY,
        learningLanguage TEXT NOT NULL,
        knownLanguage TEXT NOT NULL,
        dailyGoal INTEGER NOT NULL,
        themeMode TEXT NOT NULL
      )
    ''');

    await _seedInitialData(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Future schema migrations can be handled cleanly by version number.
  }

  Future<void> _seedInitialData(Database db) async {
    final batch = db.batch();
    for (final vocab in initialVocabularyDataset) {
      batch.insert(
        tableVocabulary,
        vocab.toDbMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    batch.insert(
      tableSettings,
      const AppSettings().toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    await batch.commit(noResult: true);
  }

  Future<List<Vocabulary>> getAllVocabulary() async {
    final db = await database;
    final rows = await db.query(tableVocabulary);
    return rows.map(Vocabulary.fromDbMap).toList();
  }

  Future<List<LearningProgress>> getAllLearningProgress() async {
    final db = await database;
    final rows = await db.query(
      tableLearningProgress,
      orderBy: 'lastStudiedAt DESC',
    );
    return rows.map(LearningProgress.fromDbMap).toList();
  }

  Future<void> upsertLearningProgress(LearningProgress progress) async {
    final db = await database;
    final existing = await db.query(
      tableLearningProgress,
      where: 'vocabularyId = ?',
      whereArgs: [progress.vocabularyId],
      limit: 1,
    );

    if (existing.isEmpty) {
      await db.insert(tableLearningProgress, progress.toDbMap());
    } else {
      await db.update(
        tableLearningProgress,
        {
          'isLearned': progress.isLearned ? 1 : 0,
          'isFlashcardStudied': progress.isFlashcardStudied ? 1 : 0,
          'lastStudiedAt': progress.lastStudiedAt.toIso8601String(),
        },
        where: 'vocabularyId = ?',
        whereArgs: [progress.vocabularyId],
      );
    }
  }

  Future<int> insertQuizResult(QuizResult result) async {
    final db = await database;
    return db.insert(tableQuizHistory, result.toDbMap());
  }

  Future<List<QuizResult>> getQuizHistory() async {
    final db = await database;
    final rows = await db.query(
      tableQuizHistory,
      orderBy: 'createdAt DESC',
    );
    return rows.map(QuizResult.fromDbMap).toList();
  }

  Future<void> saveSettingsRow(AppSettings settings) async {
    final db = await database;
    await db.insert(
      tableSettings,
      settings.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> getSettingsRow() async {
    final db = await database;
    final rows = await db.query(
      tableSettings,
      where: 'id = ?',
      whereArgs: [1],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first;
  }

  Future<void> clearLearningProgressAndQuizzes() async {
    final db = await database;
    await db.delete(tableLearningProgress);
    await db.delete(tableQuizHistory);
  }

  Future<void> close() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
    }
  }
}
