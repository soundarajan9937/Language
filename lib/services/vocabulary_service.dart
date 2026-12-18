import '../data/vocabulary_data.dart';
import '../database/database_helper.dart';
import '../models/vocabulary.dart';

class VocabularyService {
  final DatabaseHelper _dbHelper;
  List<Vocabulary> _cache = const [];

  VocabularyService({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  List<Vocabulary> get cachedAll => _cache;

  Future<List<Vocabulary>> loadAll() async {
    try {
      final items = await _dbHelper.getAllVocabulary();
      if (items.isEmpty) {
        _cache = List<Vocabulary>.from(initialVocabularyDataset);
      } else {
        _cache = items;
      }
    } catch (_) {
      _cache = List<Vocabulary>.from(initialVocabularyDataset);
    }
    return _cache;
  }

  List<String> getCategories() {
    return VocabularyCategories.all;
  }

  List<Vocabulary> filter({
    String? category,
    String query = '',
    String? difficulty,
    required String learningLanguage,
    required String knownLanguage,
  }) {
    final normalizedQuery = query.trim().toLowerCase();
    return _cache.where((item) {
      if (category != null && category != 'All' && item.category != category) {
        return false;
      }
      if (difficulty != null &&
          difficulty != 'all' &&
          item.difficulty != difficulty) {
        return false;
      }
      if (normalizedQuery.isEmpty) {
        return true;
      }

      final learningWord =
          (item.translationFor(learningLanguage) ?? '').toLowerCase();
      final knownWord =
          (item.translationFor(knownLanguage) ?? '').toLowerCase();
      final learningEx =
          (item.exampleFor(learningLanguage) ?? '').toLowerCase();
      final knownEx = (item.exampleFor(knownLanguage) ?? '').toLowerCase();
      final cat = item.category.toLowerCase();

      return learningWord.contains(normalizedQuery) ||
          knownWord.contains(normalizedQuery) ||
          learningEx.contains(normalizedQuery) ||
          knownEx.contains(normalizedQuery) ||
          cat.contains(normalizedQuery);
    }).toList();
  }

  List<Vocabulary> buildDailyLesson({
    required int dailyGoal,
    required Set<String> learnedIds,
    required String learningLanguage,
    required String knownLanguage,
  }) {
    final validItems = _cache
        .where((v) => v.hasPair(learningLanguage, knownLanguage))
        .toList();
    final unlearned =
        validItems.where((v) => !learnedIds.contains(v.id)).toList();
    final learned = validItems.where((v) => learnedIds.contains(v.id)).toList();

    final combined = <Vocabulary>[...unlearned, ...learned];
    return combined.take(dailyGoal.clamp(1, combined.length)).toList();
  }
}
