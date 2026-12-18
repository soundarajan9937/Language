class QuizResult {
  final int? id;
  final String learningLanguage;
  final String knownLanguage;
  final String category;
  final String difficulty;
  final int totalQuestions;
  final int correctAnswers;
  final int score;
  final DateTime createdAt;

  const QuizResult({
    this.id,
    required this.learningLanguage,
    required this.knownLanguage,
    required this.category,
    required this.difficulty,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.score,
    required this.createdAt,
  });

  int get wrongAnswers => (totalQuestions - correctAnswers).clamp(0, totalQuestions);

  double get percentage =>
      totalQuestions == 0 ? 0 : (correctAnswers / totalQuestions) * 100;

  String get performanceMessage {
    final pct = percentage;
    if (pct >= 90) {
      return 'Outstanding mastery! You nailed almost every word.';
    } else if (pct >= 75) {
      return 'Great job! Your vocabulary skills are growing fast.';
    } else if (pct >= 50) {
      return 'Good effort! A quick flashcard review will boost your score.';
    } else {
      return 'Keep practicing! Every session makes these words stick better.';
    }
  }

  Map<String, dynamic> toDbMap() {
    return {
      if (id != null) 'id': id,
      'learningLanguage': learningLanguage,
      'knownLanguage': knownLanguage,
      'category': category,
      'difficulty': difficulty,
      'totalQuestions': totalQuestions,
      'correctAnswers': correctAnswers,
      'score': score,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory QuizResult.fromDbMap(Map<String, dynamic> map) {
    return QuizResult(
      id: map['id'] as int?,
      learningLanguage: map['learningLanguage'] as String,
      knownLanguage: map['knownLanguage'] as String,
      category: (map['category'] as String?) ?? 'All',
      difficulty: (map['difficulty'] as String?) ?? 'easy',
      totalQuestions: map['totalQuestions'] as int,
      correctAnswers: map['correctAnswers'] as int,
      score: map['score'] as int,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
