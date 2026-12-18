import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/database_helper.dart';
import '../models/app_settings.dart';

class SettingsService extends ChangeNotifier {
  static const String _keyLearningLang = 'learning_language';
  static const String _keyKnownLang = 'known_language';
  static const String _keyDailyGoal = 'daily_goal';
  static const String _keyThemeMode = 'theme_mode';
  static const String _keySpeechRate = 'tts_speech_rate';
  static const String _keyHasSelectedLanguages = 'has_selected_languages';

  final DatabaseHelper _dbHelper;
  AppSettings _settings = const AppSettings();
  bool _loaded = false;

  SettingsService({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  AppSettings get current => _settings;
  bool get isLoaded => _loaded;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final dbRow = await _dbHelper.getSettingsRow();

    final learning = prefs.getString(_keyLearningLang) ??
        (dbRow?['learningLanguage'] as String?) ??
        'es';
    final known = prefs.getString(_keyKnownLang) ??
        (dbRow?['knownLanguage'] as String?) ??
        'en';
    final dailyGoal = prefs.getInt(_keyDailyGoal) ??
        (dbRow?['dailyGoal'] as int?) ??
        10;
    final themeMode = prefs.getString(_keyThemeMode) ??
        (dbRow?['themeMode'] as String?) ??
        'light';
    final speechRate = prefs.getDouble(_keySpeechRate) ?? 0.45;
    final hasSelected = prefs.getBool(_keyHasSelectedLanguages) ?? false;

    _settings = AppSettings(
      learningLanguage: learning,
      knownLanguage: known,
      dailyGoal: dailyGoal,
      themeMode: themeMode,
      ttsSpeechRate: speechRate,
      hasSelectedLanguages: hasSelected,
    );
    _loaded = true;
    notifyListeners();
  }

  Future<void> updateLanguages({
    required String learningLanguage,
    required String knownLanguage,
    bool markSelected = true,
  }) async {
    _settings = _settings.copyWith(
      learningLanguage: learningLanguage,
      knownLanguage: knownLanguage,
      hasSelectedLanguages: markSelected ? true : _settings.hasSelectedLanguages,
    );
    await _persist();
    notifyListeners();
  }

  Future<void> updateDailyGoal(int goal) async {
    _settings = _settings.copyWith(dailyGoal: goal.clamp(3, 50));
    await _persist();
    notifyListeners();
  }

  Future<void> updateThemeMode(String mode) async {
    _settings = _settings.copyWith(themeMode: mode);
    await _persist();
    notifyListeners();
  }

  Future<void> updateSpeechRate(double rate) async {
    _settings = _settings.copyWith(ttsSpeechRate: rate.clamp(0.2, 0.8));
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLearningLang, _settings.learningLanguage);
    await prefs.setString(_keyKnownLang, _settings.knownLanguage);
    await prefs.setInt(_keyDailyGoal, _settings.dailyGoal);
    await prefs.setString(_keyThemeMode, _settings.themeMode);
    await prefs.setDouble(_keySpeechRate, _settings.ttsSpeechRate);
    await prefs.setBool(
      _keyHasSelectedLanguages,
      _settings.hasSelectedLanguages,
    );
    await _dbHelper.saveSettingsRow(_settings);
  }
}
