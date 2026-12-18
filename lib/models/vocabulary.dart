import 'dart:convert';

class Vocabulary {
  final String id;
  final String category;
  final Map<String, String> translations;
  final Map<String, String> exampleSentences;
  final String difficulty;

  const Vocabulary({
    required this.id,
    required this.category,
    required this.translations,
    required this.exampleSentences,
    required this.difficulty,
  });

  String? translationFor(String languageCode) {
    final value = translations[languageCode]?.trim();
    if (value == null || value.isEmpty) {
      return null;
    }
    return value;
  }

  String? exampleFor(String languageCode) {
    final value = exampleSentences[languageCode]?.trim();
    if (value == null || value.isEmpty) {
      return null;
    }
    return value;
  }

  bool hasPair(String learningLanguage, String knownLanguage) {
    return translationFor(learningLanguage) != null &&
        translationFor(knownLanguage) != null;
  }

  Map<String, dynamic> toDbMap() {
    return {
      'id': id,
      'category': category,
      'translations': jsonEncode(translations),
      'exampleSentences': jsonEncode(exampleSentences),
      'difficulty': difficulty,
    };
  }

  factory Vocabulary.fromDbMap(Map<String, dynamic> map) {
    final rawTranslations =
        jsonDecode(map['translations'] as String) as Map<String, dynamic>;
    final rawExamples =
        jsonDecode(map['exampleSentences'] as String) as Map<String, dynamic>;

    return Vocabulary(
      id: map['id'] as String,
      category: map['category'] as String,
      translations: rawTranslations.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
      exampleSentences: rawExamples.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
      difficulty: map['difficulty'] as String,
    );
  }
}
