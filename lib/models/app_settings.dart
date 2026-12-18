import 'package:flutter/material.dart';

class AppSettings {
  final String learningLanguage;
  final String knownLanguage;
  final int dailyGoal;
  final String themeMode;
  final double ttsSpeechRate;
  final bool hasSelectedLanguages;

  const AppSettings({
    this.learningLanguage = 'es',
    this.knownLanguage = 'en',
    this.dailyGoal = 10,
    this.themeMode = 'light',
    this.ttsSpeechRate = 0.45,
    this.hasSelectedLanguages = false,
  });

  ThemeMode get flutterThemeMode {
    switch (themeMode) {
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      case 'light':
      default:
        return ThemeMode.light;
    }
  }

  AppSettings copyWith({
    String? learningLanguage,
    String? knownLanguage,
    int? dailyGoal,
    String? themeMode,
    double? ttsSpeechRate,
    bool? hasSelectedLanguages,
  }) {
    return AppSettings(
      learningLanguage: learningLanguage ?? this.learningLanguage,
      knownLanguage: knownLanguage ?? this.knownLanguage,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      themeMode: themeMode ?? this.themeMode,
      ttsSpeechRate: ttsSpeechRate ?? this.ttsSpeechRate,
      hasSelectedLanguages: hasSelectedLanguages ?? this.hasSelectedLanguages,
    );
  }

  Map<String, dynamic> toDbMap() {
    return {
      'id': 1,
      'learningLanguage': learningLanguage,
      'knownLanguage': knownLanguage,
      'dailyGoal': dailyGoal,
      'themeMode': themeMode,
    };
  }
}
