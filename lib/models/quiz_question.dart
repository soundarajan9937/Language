class QuizQuestion {
  final String id;
  final String vocabularyId;
  final String category;
  final String difficulty;
  final String promptWord;
  final String? promptExample;
  final List<String> options;
  final int correctIndex;
  final String correctAnswer;
  final String explanation;

  const QuizQuestion({
    required this.id,
    required this.vocabularyId,
    required this.category,
    required this.difficulty,
    required this.promptWord,
    this.promptExample,
    required this.options,
    required this.correctIndex,
    required this.correctAnswer,
    required this.explanation,
  });
}
