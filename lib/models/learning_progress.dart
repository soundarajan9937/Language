class LearningProgress {
  final int? id;
  final String vocabularyId;
  final bool isLearned;
  final bool isFlashcardStudied;
  final DateTime lastStudiedAt;

  const LearningProgress({
    this.id,
    required this.vocabularyId,
    required this.isLearned,
    this.isFlashcardStudied = false,
    required this.lastStudiedAt,
  });

  Map<String, dynamic> toDbMap() {
    return {
      if (id != null) 'id': id,
      'vocabularyId': vocabularyId,
      'isLearned': isLearned ? 1 : 0,
      'isFlashcardStudied': isFlashcardStudied ? 1 : 0,
      'lastStudiedAt': lastStudiedAt.toIso8601String(),
    };
  }

  factory LearningProgress.fromDbMap(Map<String, dynamic> map) {
    return LearningProgress(
      id: map['id'] as int?,
      vocabularyId: map['vocabularyId'] as String,
      isLearned: (map['isLearned'] as int) == 1,
      isFlashcardStudied: ((map['isFlashcardStudied'] as int?) ?? 0) == 1,
      lastStudiedAt: DateTime.parse(map['lastStudiedAt'] as String),
    );
  }
}
