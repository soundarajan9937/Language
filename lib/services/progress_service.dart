import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/learning_progress.dart';
import '../models/quiz_result.dart';
import '../models/vocabulary.dart';

class ActivityLogItem {
  final String title;
  final String subtitle;
  final DateTime timestamp;
  final ActivityType type;

  const ActivityLogItem({
    required this.title,
    required this.subtitle,
    required this.timestamp,
    required this.type,
  });
}

enum ActivityType { learnedWord, flashcard, quiz }

class DailyActivityPoint {
  final DateTime day;
  final int count;

  const DailyActivityPoint({required this.day, required this.count});
}

class ProgressService extends ChangeNotifier {
  final DatabaseHelper _dbHelper;

  final Map<String, LearningProgress> _progressByVocabId = {};
  List<QuizResult> _quizHistory = [];
  bool _loaded = false;

  ProgressService({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  bool get isLoaded => _loaded;
  List<QuizResult> get quizHistory => List.unmodifiable(_quizHistory);
  Map<String, LearningProgress> get progressMap =>
      Map.unmodifiable(_progressByVocabId);

  Set<String> get learnedVocabularyIds => _progressByVocabId.values
      .where((p) => p.isLearned)
      .map((p) => p.vocabularyId)
      .toSet();

  int get learnedWordsCount =>
      _progressByVocabId.values.where((p) => p.isLearned).length;

  int get flashcardsStudiedCount =>
      _progressByVocabId.values.where((p) => p.isFlashcardStudied).length;

  int get quizzesCompletedCount => _quizHistory.length;

  double get averageQuizScore {
    if (_quizHistory.isEmpty) return 0;
    final total = _quizHistory.fold<double>(
      0,
      (sum, item) => sum + item.percentage,
    );
    return total / _quizHistory.length;
  }

  bool isLearned(String vocabularyId) =>
      _progressByVocabId[vocabularyId]?.isLearned ?? false;

  bool isFlashcardStudied(String vocabularyId) =>
      _progressByVocabId[vocabularyId]?.isFlashcardStudied ?? false;

  int unlearnedWordsCount(int totalVocabularyCount) {
    final remaining = totalVocabularyCount - learnedWordsCount;
    return remaining < 0 ? 0 : remaining;
  }

  int get todayActivityCount {
    final now = DateTime.now();
    int count = 0;
    for (final p in _progressByVocabId.values) {
      if (_isSameDay(p.lastStudiedAt, now) &&
          (p.isLearned || p.isFlashcardStudied)) {
        count++;
      }
    }
    for (final q in _quizHistory) {
      if (_isSameDay(q.createdAt, now)) {
        count++;
      }
    }
    return count;
  }

  int get currentStreakDays {
    final activeDays = <DateTime>{};
    for (final p in _progressByVocabId.values) {
      if (p.isLearned || p.isFlashcardStudied) {
        activeDays.add(_dateOnly(p.lastStudiedAt));
      }
    }
    for (final q in _quizHistory) {
      activeDays.add(_dateOnly(q.createdAt));
    }

    if (activeDays.isEmpty) return 0;

    final today = _dateOnly(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));
    DateTime cursor;
    if (activeDays.contains(today)) {
      cursor = today;
    } else if (activeDays.contains(yesterday)) {
      cursor = yesterday;
    } else {
      return 0;
    }

    int streak = 0;
    while (activeDays.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  List<DailyActivityPoint> weeklyActivityPoints() {
    final today = _dateOnly(DateTime.now());
    final points = <DailyActivityPoint>[];

    for (int offset = 6; offset >= 0; offset--) {
      final day = today.subtract(Duration(days: offset));
      int count = 0;
      for (final p in _progressByVocabId.values) {
        if (_isSameDay(p.lastStudiedAt, day) &&
            (p.isLearned || p.isFlashcardStudied)) {
          count++;
        }
      }
      for (final q in _quizHistory) {
        if (_isSameDay(q.createdAt, day)) {
          count++;
        }
      }
      points.add(DailyActivityPoint(day: day, count: count));
    }

    return points;
  }

  List<ActivityLogItem> recentActivities(
    List<Vocabulary> allVocabulary,
    String learningLanguage,
  ) {
    final vocabMap = {for (final v in allVocabulary) v.id: v};
    final items = <ActivityLogItem>[];

    for (final p in _progressByVocabId.values) {
      if (!p.isLearned && !p.isFlashcardStudied) continue;
      final vocab = vocabMap[p.vocabularyId];
      final word = vocab?.translationFor(learningLanguage) ?? p.vocabularyId;
      items.add(
        ActivityLogItem(
          title: p.isLearned ? 'Learned "$word"' : 'Reviewed "$word"',
          subtitle: vocab?.category ?? 'Vocabulary',
          timestamp: p.lastStudiedAt,
          type: p.isLearned ? ActivityType.learnedWord : ActivityType.flashcard,
        ),
      );
    }

    for (final q in _quizHistory) {
      items.add(
        ActivityLogItem(
          title: 'Completed ${q.category} Quiz',
          subtitle:
              '${q.correctAnswers}/${q.totalQuestions} correct (${q.percentage.round()}%)',
          timestamp: q.createdAt,
          type: ActivityType.quiz,
        ),
      );
    }

    items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return items.take(8).toList();
  }

  Future<void> load() async {
    final progressRows = await _dbHelper.getAllLearningProgress();
    _progressByVocabId
      ..clear()
      ..addEntries(progressRows.map((p) => MapEntry(p.vocabularyId, p)));

    _quizHistory = await _dbHelper.getQuizHistory();
    _loaded = true;
    notifyListeners();
  }

  Future<void> toggleLearned(String vocabularyId, {bool? isLearned}) async {
    final existing = _progressByVocabId[vocabularyId];
    final nextLearned = isLearned ?? !(existing?.isLearned ?? false);
    final updated = LearningProgress(
      id: existing?.id,
      vocabularyId: vocabularyId,
      isLearned: nextLearned,
      isFlashcardStudied: existing?.isFlashcardStudied ?? false,
      lastStudiedAt: DateTime.now(),
    );

    _progressByVocabId[vocabularyId] = updated;
    await _dbHelper.upsertLearningProgress(updated);
    notifyListeners();
  }

  Future<void> markFlashcardStudied(String vocabularyId) async {
    final existing = _progressByVocabId[vocabularyId];
    final updated = LearningProgress(
      id: existing?.id,
      vocabularyId: vocabularyId,
      isLearned: existing?.isLearned ?? false,
      isFlashcardStudied: true,
      lastStudiedAt: DateTime.now(),
    );

    _progressByVocabId[vocabularyId] = updated;
    await _dbHelper.upsertLearningProgress(updated);
    notifyListeners();
  }

  Future<QuizResult> recordQuizResult(QuizResult result) async {
    final id = await _dbHelper.insertQuizResult(result);
    final saved = QuizResult(
      id: id,
      learningLanguage: result.learningLanguage,
      knownLanguage: result.knownLanguage,
      category: result.category,
      difficulty: result.difficulty,
      totalQuestions: result.totalQuestions,
      correctAnswers: result.correctAnswers,
      score: result.score,
      createdAt: result.createdAt,
    );
    _quizHistory = [saved, ..._quizHistory];
    notifyListeners();
    return saved;
  }

  Future<void> resetAllProgress() async {
    await _dbHelper.clearLearningProgressAndQuizzes();
    _progressByVocabId.clear();
    _quizHistory = [];
    notifyListeners();
  }

  DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
